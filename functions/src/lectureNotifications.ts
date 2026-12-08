export type TimestampLike =
  | { toMillis(): number }
  | { seconds: number; nanoseconds?: number }
  | Date
  | string
  | number;

export interface LectureData {
  courseId: string;
  courseCode?: string;
  courseName?: string;
  title?: string | null;
  room?: string;
  startTime?: TimestampLike;
  endTime?: TimestampLike;
  status?: 'scheduled' | 'moved' | 'cancelled' | string;
  cancellationReason?: string | null;
}

export type LectureChange =
  | { kind: 'cancelled'; reason?: string | null }
  | { kind: 'updated'; roomChanged: boolean; timeChanged: boolean };

export interface NotificationPayload {
  notification: {
    title: string;
    body: string;
  };
  data: {
    lectureId: string;
    type: string;
    changeType: string;
  };
}

export interface MulticastSendResult {
  responses: Array<{
    success: boolean;
    error?: { code?: string };
  }>;
}

export interface FirestoreLike {
  collection(name: string): {
    where(
      field: string,
      op: string,
      value: unknown,
    ): {
      get(): Promise<{
        docs: Array<{ id: string; data(): Record<string, unknown> }>;
      }>;
    };
    doc(id: string): {
      get(): Promise<{
        exists: boolean;
        id: string;
        data(): Record<string, unknown> | undefined;
      }>;
      update(data: Record<string, unknown>): Promise<unknown>;
    };
  };
}

export interface MessagingLike {
  sendEachForMulticast(message: {
    tokens: string[];
    notification: { title: string; body: string };
    data: Record<string, string>;
  }): Promise<MulticastSendResult>;
}

const INVALID_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
]);

const FCM_MULTICAST_BATCH_SIZE = 500;

export function toMillis(value: TimestampLike | undefined | null): number | null {
  if (value === undefined || value === null) return null;
  if (typeof value === 'number') return Number.isFinite(value) ? value : null;
  if (typeof value === 'string') {
    const parsed = Date.parse(value);
    return Number.isNaN(parsed) ? null : parsed;
  }
  if (value instanceof Date) return value.getTime();
  if (typeof value === 'object') {
    if ('toMillis' in value && typeof value.toMillis === 'function') {
      return value.toMillis();
    }
    if ('seconds' in value && typeof value.seconds === 'number') {
      const nanos = typeof value.nanoseconds === 'number' ? value.nanoseconds : 0;
      return value.seconds * 1000 + Math.floor(nanos / 1_000_000);
    }
  }
  return null;
}

export function detectLectureChange(
  before: LectureData | undefined,
  after: LectureData | undefined,
): LectureChange | null {
  if (!before || !after) return null;

  if (before.status !== 'cancelled' && after.status === 'cancelled') {
    return { kind: 'cancelled', reason: after.cancellationReason };
  }

  // Already cancelled lectures should not re-notify on metadata edits.
  if (after.status === 'cancelled') {
    return null;
  }

  const roomChanged = (before.room ?? '').trim() !== (after.room ?? '').trim();
  const timeChanged =
    toMillis(before.startTime) !== toMillis(after.startTime) ||
    toMillis(before.endTime) !== toMillis(after.endTime);

  if (!roomChanged && !timeChanged) {
    return null;
  }

  return { kind: 'updated', roomChanged, timeChanged };
}

function formatLectureTime(value: TimestampLike | undefined | null): string | null {
  const millis = toMillis(value);
  if (millis === null) return null;
  return new Intl.DateTimeFormat('en-GB', {
    timeZone: 'Europe/Zagreb',
    day: '2-digit',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
  }).format(new Date(millis));
}

export function buildNotificationPayload(
  lectureId: string,
  after: LectureData,
  change: LectureChange,
): NotificationPayload {
  const courseLabel =
    after.courseCode?.trim() || after.courseName?.trim() || 'Course';
  const lectureLabel = after.title?.trim()
    ? `${courseLabel} (${after.title.trim()})`
    : courseLabel;

  if (change.kind === 'cancelled') {
    const reason = change.reason?.trim();
    const body = reason
      ? `${lectureLabel} has been cancelled: ${reason}`
      : `${lectureLabel} has been cancelled.`;
    return {
      notification: {
        title: `Lecture cancelled: ${courseLabel}`,
        body,
      },
      data: {
        lectureId,
        type: 'lecture_change',
        changeType: 'cancelled',
      },
    };
  }

  const details: string[] = [];
  if (change.roomChanged && after.room?.trim()) {
    details.push(`new room ${after.room.trim()}`);
  }
  if (change.timeChanged) {
    const formattedStart = formatLectureTime(after.startTime);
    details.push(
      formattedStart ? `new time ${formattedStart}` : 'updated schedule',
    );
  }

  const changeType =
    change.roomChanged && change.timeChanged
      ? 'room_and_time_changed'
      : change.roomChanged
        ? 'room_changed'
        : 'time_changed';

  return {
    notification: {
      title: `Lecture updated: ${courseLabel}`,
      body: `${lectureLabel}: ${details.join(', ')}.`,
    },
    data: {
      lectureId,
      type: 'lecture_change',
      changeType,
    },
  };
}

export interface NotifyResult {
  notifiedTokens: number;
  removedTokens: number;
  change: LectureChange | null;
}

export async function notifyEnrolledStudentsOnLectureChange(params: {
  db: FirestoreLike;
  messaging: MessagingLike;
  lectureId: string;
  before: LectureData | undefined;
  after: LectureData | undefined;
  arrayRemove: (...elements: unknown[]) => unknown;
  serverTimestamp: () => unknown;
}): Promise<NotifyResult> {
  const {
    db,
    messaging,
    lectureId,
    before,
    after,
    arrayRemove,
    serverTimestamp,
  } = params;

  const change = detectLectureChange(before, after);
  if (!change || !after?.courseId) {
    return { notifiedTokens: 0, removedTokens: 0, change: null };
  }

  const enrolmentsSnap = await db
    .collection('enrolments')
    .where('courseId', '==', after.courseId)
    .get();

  const studentIds = Array.from(
    new Set(
      enrolmentsSnap.docs
        .map((doc) => doc.data().studentId)
        .filter((id): id is string => typeof id === 'string' && id.length > 0),
    ),
  );

  if (studentIds.length === 0) {
    return { notifiedTokens: 0, removedTokens: 0, change };
  }

  const userSnapshots = await Promise.all(
    studentIds.map((studentId) => db.collection('users').doc(studentId).get()),
  );

  const tokenToStudentIds = new Map<string, Set<string>>();
  for (const userSnap of userSnapshots) {
    if (!userSnap.exists) continue;
    const data = userSnap.data();
    const rawTokens = data?.fcmTokens;
    if (!Array.isArray(rawTokens)) continue;

    for (const token of rawTokens) {
      if (typeof token !== 'string' || token.trim().length === 0) continue;
      let owners = tokenToStudentIds.get(token);
      if (!owners) {
        owners = new Set<string>();
        tokenToStudentIds.set(token, owners);
      }
      owners.add(userSnap.id);
    }
  }

  const tokens = Array.from(tokenToStudentIds.keys());
  if (tokens.length === 0) {
    return { notifiedTokens: 0, removedTokens: 0, change };
  }

  const payload = buildNotificationPayload(lectureId, after, change);
  const invalidTokensByStudent = new Map<string, string[]>();

  for (let i = 0; i < tokens.length; i += FCM_MULTICAST_BATCH_SIZE) {
    const batch = tokens.slice(i, i + FCM_MULTICAST_BATCH_SIZE);
    const result = await messaging.sendEachForMulticast({
      tokens: batch,
      notification: payload.notification,
      data: payload.data,
    });

    result.responses.forEach((response, index) => {
      if (response.success) return;
      const code = response.error?.code;
      if (!code || !INVALID_TOKEN_CODES.has(code)) return;

      const badToken = batch[index];
      const owners = tokenToStudentIds.get(badToken);
      if (!owners) return;
      for (const studentId of owners) {
        const list = invalidTokensByStudent.get(studentId) ?? [];
        list.push(badToken);
        invalidTokensByStudent.set(studentId, list);
      }
    });
  }

  let removedTokens = 0;
  await Promise.all(
    Array.from(invalidTokensByStudent.entries()).map(([studentId, badTokens]) => {
      removedTokens += badTokens.length;
      return db
        .collection('users')
        .doc(studentId)
        .update({
          fcmTokens: arrayRemove(...badTokens),
          updatedAt: serverTimestamp(),
        });
    }),
  );

  return {
    notifiedTokens: tokens.length,
    removedTokens,
    change,
  };
}
