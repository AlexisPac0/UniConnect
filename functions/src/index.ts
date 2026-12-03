import { initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { onDocumentUpdated } from 'firebase-functions/v2/firestore';

import {
  type LectureData,
  notifyEnrolledStudentsOnLectureChange,
} from './lectureNotifications.js';

initializeApp();

export const onLectureUpdated = onDocumentUpdated(
  'lectures/{lectureId}',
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
