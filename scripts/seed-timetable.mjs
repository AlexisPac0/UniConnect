// Seeds a demo timetable for the demo student student1@uniconnect.test:
// three courses, the student's enrolments, and the lectures of the current
// week (Monday to Friday), including one moved and one cancelled lecture
// (schema: docs/specs/firestore-data-model.md).
//
// Run scripts/seed-users.mjs first: the student and the professors must
// exist. Safe to run again: documents have fixed ids and are overwritten
// (their creation time is kept), so running it next week moves the lectures
// to that week.
//
// Lecture times are in the local time zone of the machine; set TZ to force
// one (TZ=Europe/Zagreb). Running against the real project needs --prod:
//
//   GOOGLE_APPLICATION_CREDENTIALS=./service-account.json \
//   npm run seed:timetable -- --prod
//
// Against the emulators instead, set FIREBASE_AUTH_EMULATOR_HOST and
// FIRESTORE_EMULATOR_HOST (no credentials nor --prod needed).

import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue, Timestamp } from 'firebase-admin/firestore';

const PROJECT_ID = process.env.FIREBASE_PROJECT_ID ?? 'uniconnect-910ca';
const STUDENT_EMAIL = 'student1@uniconnect.test';

// Course ids are prefixed with "seed-" to stay apart from real courses.
const COURSES = [
  { id: 'seed-cs302', code: 'CS302', name: 'Mobile Application Development', professor: 'prof.martin@uniconnect.test' },
  { id: 'seed-cs210', code: 'CS210', name: 'Databases', professor: 'prof.horvat@uniconnect.test' },
  { id: 'seed-mat101', code: 'MAT101', name: 'Linear Algebra', professor: 'prof.novak@uniconnect.test' },
];

// day: 0 = Monday. Times are [hour, minute].
const LECTURES = [
  { course: 'seed-cs302', day: 0, start: [9, 0], end: [10, 30], room: 'Lab B2', title: 'Flutter widgets' },
  { course: 'seed-mat101', day: 0, start: [11, 0], end: [12, 30], room: 'Amphi Turing' },
  { course: 'seed-cs210', day: 1, start: [10, 15], end: [11, 45], room: 'Room A1', title: 'SQL joins' },
  { course: 'seed-cs302', day: 2, start: [9, 0], end: [10, 30], room: 'Lab B2', title: 'Navigation' },
  {
    course: 'seed-mat101', day: 2, start: [13, 0], end: [14, 30], room: 'Amphi Turing',
    status: 'moved',
    previous: { day: 1, start: [13, 0], end: [14, 30], room: 'Room A1' },
  },
  {
    course: 'seed-cs210', day: 3, start: [14, 0], end: [15, 30], room: 'Room A1',
    status: 'cancelled',
    cancellationReason: 'The professor is at a conference.',
  },
  { course: 'seed-cs302', day: 4, start: [9, 0], end: [10, 30], room: 'Lab B2', title: 'State management with Cubit' },
];

function fail(message) {
  console.error(message);
  process.exit(1);
}

const useEmulators =
  process.env.FIREBASE_AUTH_EMULATOR_HOST && process.env.FIRESTORE_EMULATOR_HOST;

if (!useEmulators && !process.argv.includes('--prod')) {
  fail(
    `Refusing to seed the real project ${PROJECT_ID} without --prod ` +
      '(npm run seed:timetable -- --prod), or set the emulator hosts.',
  );
}

initializeApp(
  useEmulators
    ? { projectId: PROJECT_ID }
    : { projectId: PROJECT_ID, credential: applicationDefault() },
);

const auth = getAuth();
const db = getFirestore();

// Monday 00:00 of the current week, local time.
const today = new Date();
const monday = new Date(
  today.getFullYear(),
  today.getMonth(),
  today.getDate() - ((today.getDay() + 6) % 7),
);

function at(day, [hour, minute]) {
  return Timestamp.fromDate(
    new Date(monday.getFullYear(), monday.getMonth(), monday.getDate() + day, hour, minute),
  );
}

async function userByEmail(email) {
  try {
    const user = await auth.getUserByEmail(email);
    const profile = await db.collection('users').doc(user.uid).get();
    if (!profile.exists) throw new Error('no profile');
    return { uid: user.uid, email, displayName: profile.data().displayName };
  } catch {
    fail(`User ${email} not found: run "npm run seed:users" first.`);
  }
}

// Writes the whole document, keeping its creation timestamp if it exists.
async function save(ref, data, createdField = 'createdAt') {
  const snapshot = await ref.get();
  await ref.set({
    ...data,
    [createdField]: snapshot.get(createdField) ?? FieldValue.serverTimestamp(),
  });
}

// Same format as the app (lib/features/courses/domain/entities/semester.dart):
// fall runs from September to January, spring from February to August.
function currentSemester(date) {
  const month = date.getMonth() + 1;
  if (month >= 9) return `${date.getFullYear()}-FALL`;
  if (month === 1) return `${date.getFullYear() - 1}-FALL`;
  return `${date.getFullYear()}-SPRING`;
}

console.log(`Seeding the timetable of ${STUDENT_EMAIL} into ${PROJECT_ID}${useEmulators ? ' (emulators)' : ''}`);

const student = await userByEmail(STUDENT_EMAIL);
const courses = new Map();

for (const course of COURSES) {
  const professor = await userByEmail(course.professor);
  courses.set(course.id, { ...course, professor });

  const courseRef = db.collection('courses').doc(course.id);
  const existing = await courseRef.get();
  const professorIds = new Set([...(existing.data()?.professorIds ?? []), professor.uid]);
  await save(courseRef, {
    id: course.id,
    code: course.code,
    name: course.name,
    semester: currentSemester(today),
    professorIds: [...professorIds],
    studentCount: existing.data()?.studentCount ?? 0,
    updatedAt: FieldValue.serverTimestamp(),
  });

  const enrolmentId = `${student.uid}_${course.id}`;
  await save(
    db.collection('enrolments').doc(enrolmentId),
    {
      id: enrolmentId,
      studentId: student.uid,
      courseId: course.id,
      studentName: student.displayName,
      studentEmail: student.email,
      courseCode: course.code,
      courseName: course.name,
    },
    'enrolledAt',
  );

  const enrolled = await db
    .collection('enrolments')
    .where('courseId', '==', course.id)
    .count()
    .get();
  await courseRef.update({ studentCount: enrolled.data().count });
  console.log(`course     ${course.code.padEnd(7)} ${course.name} (${professor.displayName})`);
}

for (const lecture of LECTURES) {
  const course = courses.get(lecture.course);
  // One id per course and weekday: a new run replaces last week's lecture.
  const id = `${lecture.course}-day${lecture.day}`;
  const status = lecture.status ?? 'scheduled';
  await save(db.collection('lectures').doc(id), {
    id,
    courseId: course.id,
    courseCode: course.code,
    courseName: course.name,
    professorId: course.professor.uid,
    professorName: course.professor.displayName,
    ...(lecture.title && { title: lecture.title }),
    room: lecture.room,
    startTime: at(lecture.day, lecture.start),
    endTime: at(lecture.day, lecture.end),
    status,
    ...(lecture.cancellationReason && { cancellationReason: lecture.cancellationReason }),
    ...(lecture.previous && {
      previousDetails: {
        room: lecture.previous.room,
        startTime: at(lecture.previous.day, lecture.previous.start),
        endTime: at(lecture.previous.day, lecture.previous.end),
      },
    }),
    updatedAt: FieldValue.serverTimestamp(),
  });
  const when = at(lecture.day, lecture.start).toDate().toLocaleString('en-GB', {
    weekday: 'short',
    hour: '2-digit',
    minute: '2-digit',
  });
  console.log(`lecture    ${course.code.padEnd(7)} ${when.padEnd(14)} ${status}`);
}

console.log('Done.');
