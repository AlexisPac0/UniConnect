import assert from 'node:assert/strict';
import test from 'node:test';

import {
  buildNotificationPayload,
  detectLectureChange,
  notifyEnrolledStudentsOnLectureChange,
} from '../lib/lectureNotifications.js';

function createFakeEnv({
  enrolments = [],
  users = {},
  sendResult = null,
} = {}) {
  const sentMessages = [];
  const userUpdates = [];

  const db = {
    collection(name) {
      if (name === 'enrolments') {
        return {
          where(field, op, value) {
            assert.equal(field, 'courseId');
            assert.equal(op, '==');
            return {
              async get() {
                const matching = enrolments.filter((e) => e.courseId === value);
                return {
                  docs: matching.map((e, idx) => ({
                    id: `${e.studentId}_${e.courseId}_${idx}`,
                    data: () => e,
                  })),
                };
              },
            };
          },
        };
      }

      if (name === 'users') {
        return {
          doc(id) {
            return {
              async get() {
                const data = users[id];
                return {
                  exists: Boolean(data),
                  id,
                  data: () => data,
                };
              },
              async update(patch) {
                userUpdates.push({ id, patch });
              },
            };
          },
        };
      }

      throw new Error(`Unexpected collection: ${name}`);
    },
  };

  const messaging = {
    async sendEachForMulticast(message) {
      sentMessages.push(message);
      if (sendResult) return sendResult(message);
      return {
        responses: message.tokens.map(() => ({ success: true })),
      };
    },
  };

  return { db, messaging, sentMessages, userUpdates };
}

test('detectLectureChange ignores unrelated edits', () => {
  const before = {
    courseId: 'c1',
    room: 'Room A',
    startTime: new Date('2026-12-04T09:00:00Z'),
    endTime: new Date('2026-12-04T11:00:00Z'),
    status: 'scheduled',
    title: 'Old title',
  };
  const after = { ...before, title: 'New title' };

  assert.equal(detectLectureChange(before, after), null);
});

test('detectLectureChange ignores edits on already cancelled lecture', () => {
  const before = {
    courseId: 'c1',
    room: 'Room A',
    startTime: new Date('2026-12-04T09:00:00Z'),
    endTime: new Date('2026-12-04T11:00:00Z'),
    status: 'cancelled',
  };
  const after = { ...before, room: 'Room B' };

  assert.equal(detectLectureChange(before, after), null);
});

test('notifyEnrolledStudentsOnLectureChange notifies only enrolled students on room change', async () => {
  const { db, messaging, sentMessages } = createFakeEnv({
    enrolments: [
      { courseId: 'c1', studentId: 's1' },
      { courseId: 'c1', studentId: 's2' },
      { courseId: 'c2', studentId: 's3' },
    ],
    users: {
      s1: { fcmTokens: ['tok-1', 'tok-2'] },
      s2: { fcmTokens: ['tok-2'] },
      s3: { fcmTokens: ['tok-3'] },
    },
  });

  const before = {
    courseId: 'c1',
    courseCode: 'CS-302',
    title: 'State Management',
    room: 'Hall A',
    startTime: { seconds: 1796374800, nanoseconds: 0 },
    endTime: { seconds: 1796382000, nanoseconds: 0 },
    status: 'scheduled',
  };
  const after = {
    ...before,
    room: 'Lab B2',
    status: 'moved',
  };

  const result = await notifyEnrolledStudentsOnLectureChange({
    db,
    messaging,
    lectureId: 'lec-42',
    before,
    after,
    arrayRemove: (...els) => ({ __op: 'arrayRemove', els }),
    serverTimestamp: () => '__SERVER_TIMESTAMP__',
  });

  assert.equal(result.notifiedTokens, 2);
  assert.equal(sentMessages.length, 1);
  assert.deepEqual(sentMessages[0].tokens, ['tok-1', 'tok-2']);
  assert.equal(sentMessages[0].data.lectureId, 'lec-42');
  assert.equal(sentMessages[0].data.changeType, 'room_changed');
  assert.match(sentMessages[0].notification.body, /Lab B2/);
});

test('notifyEnrolledStudentsOnLectureChange notifies on cancellation with reason', async () => {
  const { db, messaging, sentMessages } = createFakeEnv({
    enrolments: [{ courseId: 'c1', studentId: 's1' }],
    users: { s1: { fcmTokens: ['tok-1'] } },
  });

  const before = {
    courseId: 'c1',
    courseCode: 'CS-302',
    room: 'Hall A',
    startTime: new Date('2026-12-04T09:00:00Z'),
    endTime: new Date('2026-12-04T11:00:00Z'),
    status: 'scheduled',
  };
  const after = {
    ...before,
    status: 'cancelled',
    cancellationReason: 'Professor ill',
  };

  const result = await notifyEnrolledStudentsOnLectureChange({
    db,
    messaging,
    lectureId: 'lec-99',
    before,
    after,
    arrayRemove: (...els) => ({ __op: 'arrayRemove', els }),
    serverTimestamp: () => '__SERVER_TIMESTAMP__',
  });

  assert.equal(result.notifiedTokens, 1);
  assert.equal(sentMessages[0].data.lectureId, 'lec-99');
  assert.equal(sentMessages[0].data.changeType, 'cancelled');
  assert.match(sentMessages[0].notification.title, /cancelled/i);
  assert.match(sentMessages[0].notification.body, /Professor ill/);
});

test('notifyEnrolledStudentsOnLectureChange cleans up invalid tokens', async () => {
  const { db, messaging, userUpdates } = createFakeEnv({
    enrolments: [{ courseId: 'c1', studentId: 's1' }],
    users: { s1: { fcmTokens: ['valid-tok', 'dead-tok'] } },
    sendResult: () => ({
      responses: [
        { success: true },
        {
          success: false,
          error: { code: 'messaging/registration-token-not-registered' },
        },
      ],
    }),
  });

  const before = {
    courseId: 'c1',
    courseCode: 'CS-302',
    room: 'Hall A',
    startTime: new Date('2026-12-04T09:00:00Z'),
    endTime: new Date('2026-12-04T11:00:00Z'),
    status: 'scheduled',
  };
  const after = {
    ...before,
    startTime: new Date('2026-12-04T10:00:00Z'),
    endTime: new Date('2026-12-04T12:00:00Z'),
  };

  const result = await notifyEnrolledStudentsOnLectureChange({
    db,
    messaging,
    lectureId: 'lec-7',
    before,
    after,
    arrayRemove: (...els) => ({ __op: 'arrayRemove', els }),
    serverTimestamp: () => '__SERVER_TIMESTAMP__',
  });

  assert.equal(result.removedTokens, 1);
  assert.equal(userUpdates.length, 1);
  assert.equal(userUpdates[0].id, 's1');
  assert.deepEqual(userUpdates[0].patch.fcmTokens, {
    __op: 'arrayRemove',
    els: ['dead-tok'],
  });
});

test('buildNotificationPayload handles room and time change together', () => {
  const payload = buildNotificationPayload(
    'lec-1',
    {
      courseId: 'c1',
      courseCode: 'CS-302',
      room: 'Room 101',
      startTime: new Date('2026-12-04T10:00:00Z'),
      endTime: new Date('2026-12-04T12:00:00Z'),
    },
    { kind: 'updated', roomChanged: true, timeChanged: true },
  );

  assert.equal(payload.data.lectureId, 'lec-1');
  assert.equal(payload.data.changeType, 'room_and_time_changed');
  assert.match(payload.notification.body, /Room 101/);
  assert.match(payload.notification.body, /new time/);
});
