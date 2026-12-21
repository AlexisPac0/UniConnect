import { initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { onDocumentUpdated } from 'firebase-functions/v2/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { createHmac, timingSafeEqual } from 'node:crypto';

import {
  type LectureData,
  notifyEnrolledStudentsOnLectureChange,
} from './lectureNotifications.js';

initializeApp();

export const onLectureUpdated = onDocumentUpdated(
  {
    document: 'lectures/{lectureId}',
    // Deploy in the same European region as Firestore to avoid cross-region latency.
    region: 'europe-west1',
  },
  async (event) => {
    const before = event.data?.before.data() as LectureData | undefined;
    const after = event.data?.after.data() as LectureData | undefined;

    await notifyEnrolledStudentsOnLectureChange({
      db: getFirestore(),
      messaging: getMessaging(),
      lectureId: event.params.lectureId,
      before,
      after,
      arrayRemove: (...elements: unknown[]) => FieldValue.arrayRemove(...elements),
      serverTimestamp: () => FieldValue.serverTimestamp(),
    });
  },
);

function base64UrlDecode(value: string): Buffer {
  return Buffer.from(value, 'base64url');
}

function base64UrlEncode(value: Buffer): string {
  return value.toString('base64url');
}

function haversineMeters(
  latitude1: number,
  longitude1: number,
  latitude2: number,
  longitude2: number,
): number {
  const earthRadiusMeters = 6_371_000;
  const toRadians = (degrees: number) => degrees * Math.PI / 180;
  const latitudeDistance = toRadians(latitude2 - latitude1);
  const longitudeDistance = toRadians(longitude2 - longitude1);
  const firstLatitude = toRadians(latitude1);
  const secondLatitude = toRadians(latitude2);
  const haversine =
    Math.sin(latitudeDistance / 2) ** 2 +
    Math.cos(firstLatitude) * Math.cos(secondLatitude) *
      Math.sin(longitudeDistance / 2) ** 2;
  return 2 * earthRadiusMeters * Math.asin(Math.sqrt(haversine));
}

export const verifyCheckIn = onCall(
  { region: 'europe-west1' },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Sign in to check in.');
    }

    const token = request.data?.token;
    const latitude = request.data?.latitude;
    const longitude = request.data?.longitude;
    if (typeof token !== 'string' ||
        typeof latitude !== 'number' ||
        typeof longitude !== 'number') {
      throw new HttpsError('invalid-argument', 'Invalid check-in request.');
    }

    const parts = token.split('.');
    if (parts.length !== 4 || parts[0] !== 'v1') {
      throw new HttpsError('invalid-argument', 'Invalid QR code.');
    }
    const [, sessionId, windowText] = parts;
    if (!sessionId || !/^\d+$/.test(windowText)) {
      throw new HttpsError('failed-precondition', 'This attendance QR code has expired.', { kind: 'expired' });
    }
    const qrWindow = Number(windowText);
    if (!Number.isSafeInteger(qrWindow)) {
      throw new HttpsError('failed-precondition', 'This attendance QR code has expired.', { kind: 'expired' });
    }

    const db = getFirestore();
    const sessionSnapshot = await db.collection('attendance_sessions')
      .doc(sessionId)
      .get();
    if (!sessionSnapshot.exists) {
      throw new HttpsError('not-found', 'Attendance session not found.');
    }
    const session = sessionSnapshot.data();
    if (!session) {
      throw new HttpsError('not-found', 'Attendance session not found.');
    }
    if (session.status !== 'open') {
      throw new HttpsError('failed-precondition', 'Attendance session is closed.', { kind: 'closed' });
    }

    const courseId = session.courseId as string;
    const studentId = request.auth.uid;
    const enrolment = await db.collection('enrolments')
      .doc(`${studentId}_${courseId}`)
      .get();
    if (!enrolment.exists) {
      throw new HttpsError('permission-denied', 'Student is not enrolled in this course.', { kind: 'wrong-course' });
    }

    const secretSnapshot = await db.collection('attendance_sessions')
      .doc(sessionId)
      .collection('private')
      .doc('secret')
      .get();
    const secret = secretSnapshot.data()?.sessionSecret;
    if (typeof secret !== 'string') {
      throw new HttpsError('internal', 'Attendance session secret is unavailable.');
    }
    const secretBytes = base64UrlDecode(secret);
    if (secretBytes.length !== 32) {
      throw new HttpsError('internal', 'Invalid attendance session secret.');
    }

    const interval = session.tokenRotationIntervalSeconds as number;
    const currentWindow = Math.floor(Date.now() / (interval * 1000));
    if (qrWindow !== currentWindow && qrWindow !== currentWindow - 1) {
      throw new HttpsError('failed-precondition', 'This attendance QR code has expired.', { kind: 'expired' });
    }
    const expected = createHmac('sha256', secretBytes)
      .update(`${sessionId}.${qrWindow}`)
      .digest();
    const received = base64UrlDecode(parts[3]);
    if (expected.length !== received.length ||
        !timingSafeEqual(expected, received)) {
      throw new HttpsError('invalid-argument', 'Invalid QR code signature.');
    }

    const geofence = session.geofence;
    if (!geofence ||
        typeof geofence.latitude !== 'number' ||
        typeof geofence.longitude !== 'number' ||
        typeof geofence.radiusMeters !== 'number') {
      throw new HttpsError('internal', 'Attendance location area is unavailable.');
    }
    const distance = haversineMeters(
      latitude,
      longitude,
      geofence.latitude,
      geofence.longitude,
    );
    if (distance > geofence.radiusMeters) {
      throw new HttpsError('failed-precondition', 'Student is outside the attendance area.', { kind: 'outside-area' });
    }

    const lectureId = session.lectureId as string;
    const [lectureSnapshot, courseSnapshot, studentSnapshot] = await Promise.all([
      db.collection('lectures').doc(lectureId).get(),
      db.collection('courses').doc(courseId).get(),
      db.collection('users').doc(studentId).get(),
    ]);
    if (!lectureSnapshot.exists || !courseSnapshot.exists) {
      throw new HttpsError('not-found', 'Lecture or course not found.');
    }
    const lecture = lectureSnapshot.data();
    const course = courseSnapshot.data();
    if (lecture?.courseId !== courseId) {
      throw new HttpsError('failed-precondition', 'QR code belongs to the wrong course.', { kind: 'wrong-course' });
    }

    const student = studentSnapshot.data();
    await db.collection('attendance_records').doc(`${sessionId}_${studentId}`).set({
      id: `${sessionId}_${studentId}`,
      sessionId,
      lectureId,
      courseId,
      studentId,
      studentName: typeof student?.displayName === 'string'
        ? student.displayName
        : 'Unknown student',
      studentEmail: typeof student?.email === 'string'
        ? student.email
        : '',
      status: 'present',
      checkInMethod: 'qr',
      checkInTime: FieldValue.serverTimestamp(),
      studentLocation: { latitude, longitude },
      isManualCorrection: false,
      correctedByProfessorId: null,
      correctedAt: null,
    });

    return {
      courseId,
      courseCode: typeof course?.code === 'string' ? course.code : '',
      courseName: typeof course?.name === 'string' ? course.name : '',
      lectureId,
      lectureTitle: typeof lecture?.title === 'string' ? lecture.title : null,
    };
  },
);
