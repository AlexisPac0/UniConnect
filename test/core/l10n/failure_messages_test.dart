import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/features/auth/domain/failures/auth_failures.dart';
import 'package:uniconnect/features/auth/presentation/auth_failure_messages.dart';
import 'package:uniconnect/features/courses/domain/failures/course_failures.dart';
import 'package:uniconnect/features/courses/presentation/course_failure_messages.dart';
import 'package:uniconnect/features/profile/domain/failures/profile_failures.dart';
import 'package:uniconnect/features/profile/presentation/session/session_failure_messages.dart';
import 'package:uniconnect/features/timetable/domain/failures/timetable_failures.dart';
import 'package:uniconnect/features/timetable/presentation/timetable_failure_messages.dart';

class OtherFailure extends AppFailure {
  const OtherFailure() : super('Something else');
}

/// The UI never shows `AppFailure.message`: each failure type is mapped to
/// a translated message.
void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final hr = lookupAppLocalizations(const Locale('hr'));

  group('core failures', () {
    test('each type has its own message', () {
      expect(en.failureMessage(const NetworkFailure()), en.errorNetwork);
      expect(en.failureMessage(const NotFoundFailure()), en.errorNotFound);
      expect(en.failureMessage(const PermissionFailure()), en.errorPermission);
      expect(en.failureMessage(const SignedOutFailure()), en.errorSignedOut);
      expect(en.failureMessage(const UnexpectedFailure()), en.errorUnexpected);
    });

    test('an unknown failure gets the generic message', () {
      expect(en.failureMessage(const OtherFailure()), en.errorUnexpected);
    });

    test('unexpected replaces the generic message only', () {
      expect(
        en.failureMessage(const UnexpectedFailure(), unexpected: 'Oops'),
        'Oops',
      );
      expect(
        en.failureMessage(const NetworkFailure(), unexpected: 'Oops'),
        en.errorNetwork,
      );
    });

    test('messages follow the language', () {
      expect(
        hr.failureMessage(const NetworkFailure()),
        'Provjerite internetsku vezu i pokušajte ponovno.',
      );
    });
  });

  test('auth failures', () {
    expect(
      hr.signInFailureMessage(const InvalidCredentialsFailure()),
      hr.authErrorInvalidCredentials,
    );
    expect(
      en.signInFailureMessage(const MissingCredentialsFailure()),
      en.authErrorMissingCredentials,
    );
    expect(
      en.signInFailureMessage(const UserDisabledFailure()),
      en.authErrorUserDisabled,
    );
    expect(
      en.signInFailureMessage(const TooManyAttemptsFailure()),
      en.authErrorTooManyAttempts,
    );
    expect(
      en.signInFailureMessage(const UnexpectedFailure()),
      en.authErrorSignIn,
    );
    expect(
      en.signOutFailureMessage(const UnexpectedFailure()),
      en.authErrorSignOut,
    );
  });

  test('password reset failures', () {
    expect(
      en.passwordResetFailureMessage(const MissingEmailFailure()),
      en.authErrorMissingEmail,
    );
    expect(
      hr.passwordResetFailureMessage(const InvalidEmailFailure()),
      hr.authErrorInvalidEmail,
    );
    expect(
      en.passwordResetFailureMessage(const TooManyAttemptsFailure()),
      en.authErrorTooManyAttempts,
    );
    expect(
      en.passwordResetFailureMessage(const NetworkFailure()),
      en.errorNetwork,
    );
    expect(
      en.passwordResetFailureMessage(const UnexpectedFailure()),
      en.authErrorPasswordReset,
    );
  });

  test('session failures', () {
    expect(
      en.sessionFailureMessage(const ProfileNotFoundFailure()),
      en.profileErrorNotFound,
    );
    expect(
      en.sessionFailureMessage(const InvalidRoleFailure()),
      en.profileErrorInvalidRole,
    );
    expect(
      en.sessionFailureMessage(const UnexpectedFailure()),
      en.profileErrorLoad,
    );
    expect(
      en.sessionFailureMessage(const PermissionFailure()),
      en.errorPermission,
    );
  });

  group('course failures', () {
    test('course-specific types', () {
      expect(
        en.courseFailureMessage(
          const InvalidCourseFailure(),
          CourseAction.create,
        ),
        en.coursesErrorInvalid,
      );
      expect(
        en.courseFailureMessage(
          const CourseCodeTakenFailure(),
          CourseAction.save,
        ),
        en.coursesErrorCodeTaken,
      );
      expect(
        en.courseFailureMessage(const NotFoundFailure(), CourseAction.delete),
        en.coursesErrorNotFound,
      );
    });

    test('an unexpected failure says which action failed', () {
      const failure = UnexpectedFailure();
      expect(
        en.courseFailureMessage(failure, CourseAction.load),
        en.coursesErrorLoad,
      );
      expect(
        en.courseFailureMessage(failure, CourseAction.create),
        en.coursesErrorCreate,
      );
      expect(
        en.courseFailureMessage(failure, CourseAction.save),
        en.coursesErrorSave,
      );
      expect(
        en.courseFailureMessage(failure, CourseAction.delete),
        en.coursesErrorDelete,
      );
      expect(
        en.courseFailureMessage(failure, CourseAction.loadTeachers),
        en.courseTeachersErrorLoad,
      );
      expect(
        en.courseFailureMessage(failure, CourseAction.updateTeachers),
        en.courseTeachersErrorUpdate,
      );
      expect(
        en.courseFailureMessage(failure, CourseAction.loadStudents),
        en.courseStudentsErrorLoad,
      );
      expect(
        en.courseFailureMessage(failure, CourseAction.updateStudents),
        en.courseStudentsErrorUpdate,
      );
    });
  });

  group('timetable failures', () {
    test('timetable-specific types', () {
      expect(
        en.timetableFailureMessage(
          const LectureNotFoundFailure(),
          TimetableAction.loadLecture,
        ),
        en.lectureErrorNotFound,
      );
      expect(
        en.timetableFailureMessage(
          const MissingRoomFailure(),
          TimetableAction.schedule,
        ),
        en.scheduleLectureRoomRequired,
      );
      expect(
        hr.timetableFailureMessage(
          const LectureEndsBeforeStartFailure(),
          TimetableAction.schedule,
        ),
        hr.scheduleLectureErrorEndBeforeStart,
      );
      expect(
        en.timetableFailureMessage(
          const NotCourseProfessorFailure(),
          TimetableAction.schedule,
        ),
        en.scheduleLectureErrorNotProfessor,
      );
      expect(
        en.timetableFailureMessage(
          const SignedOutFailure(),
          TimetableAction.loadCourses,
        ),
        en.errorSignedOut,
      );
    });

    test('an unexpected failure says which action failed', () {
      const failure = UnexpectedFailure();
      expect(
        en.timetableFailureMessage(failure, TimetableAction.loadTimetable),
        en.timetableErrorLoad,
      );
      expect(
        en.timetableFailureMessage(failure, TimetableAction.loadLecture),
        en.lectureErrorLoad,
      );
      expect(
        en.timetableFailureMessage(failure, TimetableAction.loadCourses),
        en.scheduleLectureErrorLoadCourses,
      );
      expect(
        en.timetableFailureMessage(failure, TimetableAction.schedule),
        en.scheduleLectureErrorSchedule,
      );
    });
  });
}
