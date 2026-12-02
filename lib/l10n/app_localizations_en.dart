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
  String lectureTitle(String lectureId) {
    return 'Lecture $lectureId';
  }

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
}
