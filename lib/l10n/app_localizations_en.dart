// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'UniConnect';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonComingSoonTitle => 'Coming soon';

  @override
  String get commonComingSoonMessage =>
      'This screen has not been implemented yet.';

  @override
  String get commonPageNotFound => 'Page not found';

  @override
  String get commonDone => 'Done';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorNetwork =>
      'Please check your internet connection and try again.';

  @override
  String get errorNotFound => 'The requested item was not found.';

  @override
  String get errorPermission => 'You are not allowed to perform this action.';

  @override
  String get errorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get errorSignedOut => 'Please sign in again.';

  @override
  String get loginSubtitle => 'Sign in to continue';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get passwordResetTitle => 'Reset your password';

  @override
  String get passwordResetMessage =>
      'Enter your email and we will send you a link to choose a new password.';

  @override
  String get passwordResetSend => 'Send link';

  @override
  String get passwordResetSentTitle => 'Check your inbox';

  @override
  String passwordResetSentMessage(String email) {
    return 'If an account exists for $email, you will receive an email with a link to reset your password.';
  }

  @override
  String get passwordResetBackToSignIn => 'Back to sign in';

  @override
  String get authErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrorMissingCredentials =>
      'Please enter your email and password.';

  @override
  String get authErrorUserDisabled =>
      'This account has been disabled. Contact your administrator.';

  @override
  String get authErrorTooManyAttempts =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authErrorSignIn => 'Could not sign you in. Please try again.';

  @override
  String get authErrorSignOut => 'Could not log you out. Please try again.';

  @override
  String get authErrorMissingEmail => 'Please enter your email.';

  @override
  String get authErrorInvalidEmail => 'Please enter a valid email address.';

  @override
  String get authErrorPasswordReset =>
      'Could not send the reset email. Please try again.';

  @override
  String get logoutAction => 'Log out';

  @override
  String get logoutDialogTitle => 'Log out?';

  @override
  String get logoutDialogMessage =>
      'You will need to sign in again to use UniConnect.';

  @override
  String get profileErrorNotFound =>
      'Your user profile could not be found. Please contact an administrator.';

  @override
  String get profileErrorInvalidRole =>
      'Your account has an invalid role. Please contact an administrator.';

  @override
  String get profileErrorLoad =>
      'Could not load your profile. Please try again.';

  @override
  String get homeWelcome => 'Welcome to UniConnect';

  @override
  String homeRoleSpace(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'student': 'Student space',
      'professor': 'Professor space',
      'admin': 'Administrator space',
      'other': 'Your space',
    });
    return '$_temp0';
  }

  @override
  String get homeErrorLoad =>
      'Could not load your home screen. Please try again.';

  @override
  String get homeItemStudentTimetableTitle => 'Your timetable';

  @override
  String get homeItemStudentTimetableDescription =>
      'See your lectures of the week and get notified when one changes.';

  @override
  String get homeItemStudentCheckInTitle => 'Attendance check-in';

  @override
  String get homeItemStudentCheckInDescription =>
      'Scan the QR code shown in the lecture room to confirm your attendance.';

  @override
  String get homeItemStudentAttendanceTitle => 'My attendance';

  @override
  String get homeItemStudentAttendanceDescription =>
      'Follow your attendance rate for each course.';

  @override
  String get homeItemProfessorTimetableTitle => 'Your teaching schedule';

  @override
  String get homeItemProfessorTimetableDescription =>
      'See your upcoming lectures and update sessions.';

  @override
  String get homeItemProfessorScheduleLectureTitle => 'Schedule a lecture';

  @override
  String get homeItemProfessorScheduleLectureDescription =>
      'Add a lecture of one of your courses to the timetable.';

  @override
  String get homeItemProfessorSessionTitle => 'Start an attendance session';

  @override
  String get homeItemProfessorSessionDescription =>
      'Display a QR code so that students can check in.';

  @override
  String get homeItemProfessorDashboardTitle => 'Attendance';

  @override
  String get homeItemProfessorDashboardDescription =>
      'Review attendance statistics for your courses.';

  @override
  String get homeItemAdminCoursesTitle => 'Courses';

  @override
  String get homeItemAdminCoursesDescription =>
      'Create courses and assign professors and students.';

  @override
  String get homeItemAdminTimetableTitle => 'Timetable';

  @override
  String get homeItemAdminTimetableDescription =>
      'Manage lectures and the university schedule.';

  @override
  String get homeItemAdminAttendanceTitle => 'Attendance overview';

  @override
  String get homeItemAdminAttendanceDescription =>
      'Monitor attendance across all courses.';

  @override
  String get timetableTitle => 'Timetable';

  @override
  String get timetableToday => 'Today';

  @override
  String timetableTodayLabel(String date) {
    return 'Today · $date';
  }

  @override
  String get timetableDay => 'Day';

  @override
  String get timetableWeek => 'Week';

  @override
  String get timetablePreviousDay => 'Previous day';

  @override
  String get timetableNextDay => 'Next day';

  @override
  String get timetablePreviousWeek => 'Previous week';

  @override
  String get timetableNextWeek => 'Next week';

  @override
  String get timetableChangeView => 'Change view';

  @override
  String get timetableEmptyDay => 'No lectures this day';

  @override
  String get timetableEmptyWeek => 'No lectures this week';

  @override
  String get timetableEmptyMessage =>
      'The lectures of the courses you are enrolled in will appear here.';

  @override
  String timetableOffline(String date) {
    return 'Offline – timetable from $date. It may be out of date.';
  }

  @override
  String get timetableOfflineUnknownDate =>
      'Offline – this timetable may be out of date.';

  @override
  String get timetableErrorLoad =>
      'Could not load your timetable. Please try again.';

  @override
  String get lectureStatusScheduled => 'Scheduled';

  @override
  String get lectureStatusMoved => 'Moved';

  @override
  String get lectureStatusCancelled => 'Cancelled';

  @override
  String get lectureDetailsTitle => 'Lecture';

  @override
  String get lectureNotFoundTitle => 'Lecture not found';

  @override
  String get lectureErrorNotFound =>
      'This lecture could not be found. It may have been removed, or it is not part of your courses.';

  @override
  String get lectureErrorLoad =>
      'Could not load this lecture. Please try again.';

  @override
  String get lectureCancelledTitle => 'This lecture is cancelled';

  @override
  String get lectureCancelledNoReason => 'No reason was given.';

  @override
  String get lectureMovedTitle => 'This lecture was moved';

  @override
  String lectureMovedPrevious(String date) {
    return 'Previously: $date';
  }

  @override
  String lectureMovedPreviousTimeAndRoom(String time, String room) {
    return '$time · $room';
  }

  @override
  String get lectureMovedUnknown => 'Its previous time and room are not known.';

  @override
  String get lectureDateLabel => 'Date';

  @override
  String get lectureTimeLabel => 'Time';

  @override
  String get lectureRoomLabel => 'Room';

  @override
  String get lectureProfessorLabel => 'Professor';

  @override
  String get scheduleLectureTitle => 'Schedule a lecture';

  @override
  String get scheduleLectureNoCoursesTitle => 'No course to schedule';

  @override
  String get scheduleLectureNoCoursesMessage =>
      'You do not teach any course yet. Ask an administrator to add you as a professor of a course.';

  @override
  String get scheduleLectureCourseLabel => 'Course';

  @override
  String get scheduleLectureCourseRequired => 'Please choose a course.';

  @override
  String get scheduleLectureTitleLabel => 'Title (optional)';

  @override
  String get scheduleLectureTitleHint => 'e.g. Introduction to Flutter';

  @override
  String get scheduleLectureRoomHint => 'e.g. Amphi Turing';

  @override
  String get scheduleLectureRoomRequired => 'Please enter a room.';

  @override
  String get scheduleLectureStartsAt => 'Starts at';

  @override
  String get scheduleLectureEndsAt => 'Ends at';

  @override
  String get scheduleLectureSubmit => 'Schedule lecture';

  @override
  String get scheduleLectureSuccessTitle => 'Lecture scheduled';

  @override
  String get scheduleLectureSuccessMessage =>
      'Students enrolled in this course will see it in their timetable.';

  @override
  String get scheduleLectureAnother => 'Schedule another lecture';

  @override
  String get scheduleLectureErrorEndBeforeStart =>
      'The lecture must end after it starts.';

  @override
  String get scheduleLectureErrorNotProfessor =>
      'You can only schedule lectures for the courses you teach.';

  @override
  String get scheduleLectureErrorLoadCourses =>
      'Could not load your courses. Please try again.';

  @override
  String get scheduleLectureErrorSchedule =>
      'Could not schedule the lecture. Please try again.';

  @override
  String get attendanceSessionTitle => 'Attendance session';

  @override
  String get attendanceScanTitle => 'Scan QR code';

  @override
  String get attendanceDashboardTitle => 'Attendance dashboard';

  @override
  String get myAttendanceTitle => 'My attendance';

  @override
  String get coursesTitle => 'Courses';

  @override
  String get coursesAdd => 'Add course';

  @override
  String get coursesEmptyTitle => 'No courses yet';

  @override
  String get coursesEmptyMessage => 'Add the first course of the catalogue.';

  @override
  String coursesTileSubtitle(String code, String semester) {
    return '$code · $semester';
  }

  @override
  String coursesEditTooltip(String code) {
    return 'Edit $code';
  }

  @override
  String coursesDeleteTooltip(String code) {
    return 'Delete $code';
  }

  @override
  String coursesManageTeachersTooltip(String code) {
    return 'Manage teachers for $code';
  }

  @override
  String coursesManageStudentsTooltip(String code) {
    return 'Manage students for $code';
  }

  @override
  String courseMembersTitle(String courseId) {
    return 'Members of $courseId';
  }

  @override
  String get coursesDeleteDialogTitle => 'Delete course?';

  @override
  String coursesDeleteDialogMessage(String name, String code) {
    return '$name ($code) and its enrolments will be permanently deleted.';
  }

  @override
  String get coursesDeleteConfirm => 'Delete';

  @override
  String coursesDeleted(String code) {
    return '$code deleted.';
  }

  @override
  String get coursesErrorLoad =>
      'Could not load the courses. Please try again.';

  @override
  String get coursesErrorCreate =>
      'Could not create the course. Please try again.';

  @override
  String get coursesErrorSave => 'Could not save the course. Please try again.';

  @override
  String get coursesErrorDelete =>
      'Could not delete the course. Please try again.';

  @override
  String get coursesErrorNotFound =>
      'This course no longer exists. Refresh the list.';

  @override
  String get coursesErrorInvalid =>
      'A course needs a name, a code and a semester.';

  @override
  String get coursesErrorCodeTaken => 'A course with this code already exists.';

  @override
  String courseTeachersTitle(String code) {
    return 'Teachers · $code';
  }

  @override
  String get courseTeachersSearch => 'Search teachers by name or email';

  @override
  String get courseTeachersEmptyTitle => 'No teachers found';

  @override
  String get courseTeachersEmptyMessage =>
      'There are no professor accounts to assign.';

  @override
  String get courseTeachersErrorLoad =>
      'Could not load the professors. Please try again.';

  @override
  String get courseTeachersErrorUpdate =>
      'Could not update the teachers of the course. Please try again.';

  @override
  String courseStudentsTitle(String code) {
    return 'Students · $code';
  }

  @override
  String get courseStudentsSearch => 'Search students by name or email';

  @override
  String get courseStudentsEmptyTitle => 'No students found';

  @override
  String get courseStudentsEmptyMessage =>
      'There are no student accounts to enrol.';

  @override
  String get courseStudentsErrorLoad =>
      'Could not load the students. Please try again.';

  @override
  String get courseStudentsErrorUpdate =>
      'Could not update the enrolments of the course. Please try again.';

  @override
  String get courseMembersNoMatchTitle => 'No matches';

  @override
  String get courseMembersNoMatchMessage => 'Try a different name or email.';

  @override
  String get courseFormNewTitle => 'New course';

  @override
  String get courseFormEditTitle => 'Edit course';

  @override
  String get courseFormNameLabel => 'Name';

  @override
  String get courseFormNameHint => 'Mobile Application Development';

  @override
  String get courseFormCodeLabel => 'Code';

  @override
  String get courseFormCodeHint => 'CS302';

  @override
  String get courseFormSemesterLabel => 'Semester';

  @override
  String courseFormSemesterCurrent(String semester) {
    return '$semester (current)';
  }

  @override
  String get courseFormRequired => 'Required';

  @override
  String get courseFormCreate => 'Create';

  @override
  String get courseFormSave => 'Save';

  @override
  String semesterFall(String startYear, String endYear) {
    return 'Fall $startYear';
  }

  @override
  String semesterSpring(String startYear, String endYear) {
    return 'Spring $endYear';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageSystemSubtitle =>
      'Follows the language of your device';

  @override
  String get languageNameCroatian => 'Hrvatski';

  @override
  String get languageNameEnglish => 'English';

  @override
  String get attendanceSessionChooseLecture =>
      'Choose the lecture to take attendance for.';

  @override
  String get attendanceSessionNoLectureTitle => 'No lecture today';

  @override
  String get attendanceSessionNoLectureMessage =>
      'You can take attendance for the lectures you give today.';

  @override
  String get attendanceSessionOpenTitle => 'Attendance is open';

  @override
  String attendanceSessionOpenedAt(String time) {
    return 'Opened at $time';
  }

  @override
  String attendanceQrCountdown(int seconds) {
    return 'New code in $seconds s';
  }

  @override
  String get attendanceQrError =>
      'Could not load the QR code. Please try again.';

  @override
  String get attendanceSessionOpenHint =>
      'Students can check in until you close the session.';

  @override
  String get attendanceSessionClose => 'Close session';

  @override
  String get attendanceSessionCloseConfirmTitle => 'Close the session?';

  @override
  String get attendanceSessionCloseConfirmMessage =>
      'Students will no longer be able to check in.';

  @override
  String get attendanceSessionCloseConfirm => 'Close';

  @override
  String get attendanceSessionClosedTitle => 'Session closed';

  @override
  String get attendanceSessionBackToLectures => 'Back to my lectures';

  @override
  String get attendanceSessionErrorLoad =>
      'Could not load your lectures. Please try again.';

  @override
  String get attendanceSessionErrorOpen =>
      'Could not open the session. Please try again.';

  @override
  String get attendanceSessionErrorClose =>
      'Could not close the session. Please try again.';

  @override
  String get attendanceSessionErrorNotProfessor =>
      'You can only take attendance for your own lectures.';

  @override
  String get attendanceSessionErrorCancelled => 'This lecture is cancelled.';

  @override
  String get checkInLocationExplanationTitle => 'Your location is needed';

  @override
  String get checkInLocationExplanationMessage =>
      'To confirm your attendance, UniConnect checks that you are at the faculty. Your location is read only while you check in, never in the background. On the next screen, allow the precise location.';

  @override
  String get checkInLocationContinue => 'Continue';

  @override
  String get checkInLocationRefusedTitle => 'Check-in not possible';

  @override
  String get checkInLocationOpenAppSettings => 'Open app settings';

  @override
  String get checkInLocationOpenDeviceSettings => 'Turn on location';

  @override
  String get checkInLocationErrorDenied =>
      'Without your location, UniConnect cannot confirm that you are at the faculty. Try again and allow access to the location.';

  @override
  String get checkInLocationErrorBlocked =>
      'Access to the location is blocked for UniConnect. Allow it in the app settings, then try again.';

  @override
  String get checkInLocationErrorApproximate =>
      'Your approximate location is not enough to confirm that you are at the faculty. Allow the precise location, then try again.';

  @override
  String get checkInLocationErrorDisabled =>
      'Location is turned off on your device. Turn it on, then try again.';

  @override
  String get checkInLocationErrorUnavailable =>
      'Your position could not be found. Move closer to a window or go outside, then try again.';

  @override
  String checkInLocationErrorInaccurate(String accuracy, String radius) {
    return 'Your position is not accurate enough: the margin of error is about $accuracy, more than the allowed radius of $radius. Move closer to a window or go outside, then try again.';
  }

  @override
  String get checkInLocationErrorAccuracyUnknown =>
      'The accuracy of your position is unknown, so it cannot be verified. Please try again.';

  @override
  String checkInLocationErrorOutside(String distance, String radius) {
    return 'You are outside the faculty area: about $distance from its center, and the allowed radius is $radius. Your attendance was not recorded.';
  }
}
