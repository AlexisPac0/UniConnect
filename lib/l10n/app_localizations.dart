import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hr'),
  ];

  /// Name of the app (brand, usually not translated).
  ///
  /// In en, this message translates to:
  /// **'UniConnect'**
  String get appTitle;

  /// Button closing a dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Button running a failed action again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Read by screen readers on a progress spinner.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// Title of a screen that is not implemented yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get commonComingSoonTitle;

  /// Message of a screen that is not implemented yet.
  ///
  /// In en, this message translates to:
  /// **'This screen has not been implemented yet.'**
  String get commonComingSoonMessage;

  /// Title of the screen shown for an unknown link.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get commonPageNotFound;

  /// Button closing a dialog or a finished flow.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Title above an error message, with a retry button.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// The device is offline or the server could not be reached.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get errorNetwork;

  /// Something the user asked for does not exist.
  ///
  /// In en, this message translates to:
  /// **'The requested item was not found.'**
  String get errorNotFound;

  /// The user's role does not allow the action.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to perform this action.'**
  String get errorPermission;

  /// Generic message for an unexpected error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnexpected;

  /// Error when the session ended before an action.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errorSignedOut;

  /// Subtitle of the login screen, below the app name.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get loginSubtitle;

  /// Label of the email address field of the login screen.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// Label of the password field of the login screen.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// Tooltip of the button revealing the typed password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// Tooltip of the button hiding the typed password.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// Button of the login screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// Login link opening the password reset dialog.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// Title of the password reset dialog.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get passwordResetTitle;

  /// Explanation in the password reset dialog.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send you a link to choose a new password.'**
  String get passwordResetMessage;

  /// Button sending the password reset email.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get passwordResetSend;

  /// Title once the password reset email is sent.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get passwordResetSentTitle;

  /// Message once the password reset email is sent; does not reveal whether the account exists.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, you will receive an email with a link to reset your password.'**
  String passwordResetSentMessage(String email);

  /// Button closing the password reset dialog.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get passwordResetBackToSignIn;

  /// Sign-in failed: wrong email or password (deliberately does not say which).
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authErrorInvalidCredentials;

  /// Sign-in attempted with an empty email or password.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email and password.'**
  String get authErrorMissingCredentials;

  /// Sign-in failed: the account was disabled by an administrator.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Contact your administrator.'**
  String get authErrorUserDisabled;

  /// Sign-in temporarily blocked after too many failed attempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authErrorTooManyAttempts;

  /// Sign-in failed for an unexpected reason.
  ///
  /// In en, this message translates to:
  /// **'Could not sign you in. Please try again.'**
  String get authErrorSignIn;

  /// Log out failed for an unexpected reason.
  ///
  /// In en, this message translates to:
  /// **'Could not log you out. Please try again.'**
  String get authErrorSignOut;

  /// Password reset error: the email is empty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email.'**
  String get authErrorMissingEmail;

  /// Password reset error: the email is badly formatted.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authErrorInvalidEmail;

  /// Password reset error, unexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not send the reset email. Please try again.'**
  String get authErrorPasswordReset;

  /// Tooltip of the log out button, and confirm button of the log out dialog.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutAction;

  /// Title of the dialog confirming the log out.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutDialogTitle;

  /// Message of the dialog confirming the log out.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to use UniConnect.'**
  String get logoutDialogMessage;

  /// Shown on the login screen when the signed-in user has no profile.
  ///
  /// In en, this message translates to:
  /// **'Your user profile could not be found. Please contact an administrator.'**
  String get profileErrorNotFound;

  /// Shown on the login screen when the user's role is unknown.
  ///
  /// In en, this message translates to:
  /// **'Your account has an invalid role. Please contact an administrator.'**
  String get profileErrorInvalidRole;

  /// Shown on the login screen when the profile failed to load.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Please try again.'**
  String get profileErrorLoad;

  /// Heading of the home screen.
  ///
  /// In en, this message translates to:
  /// **'Welcome to UniConnect'**
  String get homeWelcome;

  /// Subtitle of the home screen, naming the space of the user's role.
  ///
  /// In en, this message translates to:
  /// **'{role, select, student{Student space} professor{Professor space} admin{Administrator space} other{Your space}}'**
  String homeRoleSpace(String role);

  /// The content of the home screen failed to load.
  ///
  /// In en, this message translates to:
  /// **'Could not load your home screen. Please try again.'**
  String get homeErrorLoad;

  /// Student home shortcut to the timetable.
  ///
  /// In en, this message translates to:
  /// **'Your timetable'**
  String get homeItemStudentTimetableTitle;

  /// Description of the student timetable shortcut.
  ///
  /// In en, this message translates to:
  /// **'See your lectures of the week and get notified when one changes.'**
  String get homeItemStudentTimetableDescription;

  /// Student home shortcut to scan the attendance QR code.
  ///
  /// In en, this message translates to:
  /// **'Attendance check-in'**
  String get homeItemStudentCheckInTitle;

  /// Description of the attendance check-in shortcut.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code shown in the lecture room to confirm your attendance.'**
  String get homeItemStudentCheckInDescription;

  /// Student home shortcut to their own attendance record.
  ///
  /// In en, this message translates to:
  /// **'My attendance'**
  String get homeItemStudentAttendanceTitle;

  /// Description of the my attendance shortcut.
  ///
  /// In en, this message translates to:
  /// **'Follow your attendance rate for each course.'**
  String get homeItemStudentAttendanceDescription;

  /// Professor home shortcut to their timetable.
  ///
  /// In en, this message translates to:
  /// **'Your teaching schedule'**
  String get homeItemProfessorTimetableTitle;

  /// Description of the professor timetable shortcut.
  ///
  /// In en, this message translates to:
  /// **'See your upcoming lectures and update sessions.'**
  String get homeItemProfessorTimetableDescription;

  /// Professor home shortcut to schedule a lecture.
  ///
  /// In en, this message translates to:
  /// **'Schedule a lecture'**
  String get homeItemProfessorScheduleLectureTitle;

  /// Description of the schedule lecture shortcut.
  ///
  /// In en, this message translates to:
  /// **'Add a lecture of one of your courses to the timetable.'**
  String get homeItemProfessorScheduleLectureDescription;

  /// Professor home shortcut to open an attendance session.
  ///
  /// In en, this message translates to:
  /// **'Start an attendance session'**
  String get homeItemProfessorSessionTitle;

  /// Description of the attendance session shortcut.
  ///
  /// In en, this message translates to:
  /// **'Display a QR code so that students can check in.'**
  String get homeItemProfessorSessionDescription;

  /// Professor home shortcut to attendance statistics.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get homeItemProfessorDashboardTitle;

  /// Description of the professor attendance shortcut.
  ///
  /// In en, this message translates to:
  /// **'Review attendance statistics for your courses.'**
  String get homeItemProfessorDashboardDescription;

  /// Administrator home shortcut to course management.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get homeItemAdminCoursesTitle;

  /// Description of the course management shortcut.
  ///
  /// In en, this message translates to:
  /// **'Create courses and assign professors and students.'**
  String get homeItemAdminCoursesDescription;

  /// Administrator home shortcut to the timetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get homeItemAdminTimetableTitle;

  /// Description of the administrator timetable shortcut.
  ///
  /// In en, this message translates to:
  /// **'Manage lectures and the university schedule.'**
  String get homeItemAdminTimetableDescription;

  /// Administrator home shortcut to attendance statistics.
  ///
  /// In en, this message translates to:
  /// **'Attendance overview'**
  String get homeItemAdminAttendanceTitle;

  /// Description of the administrator attendance shortcut.
  ///
  /// In en, this message translates to:
  /// **'Monitor attendance across all courses.'**
  String get homeItemAdminAttendanceDescription;

  /// Title of the timetable screen.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get timetableTitle;

  /// Timetable button going back to today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get timetableToday;

  /// Label of the current day in the timetable.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String timetableTodayLabel(String date);

  /// Timetable view showing one day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get timetableDay;

  /// Timetable view showing one week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get timetableWeek;

  /// Tooltip of the timetable navigation.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get timetablePreviousDay;

  /// Tooltip of the timetable navigation.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get timetableNextDay;

  /// Tooltip of the timetable navigation.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get timetablePreviousWeek;

  /// Tooltip of the timetable navigation.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get timetableNextWeek;

  /// Tooltip of the timetable button picking a view (list, grid).
  ///
  /// In en, this message translates to:
  /// **'Change view'**
  String get timetableChangeView;

  /// Empty timetable, day view.
  ///
  /// In en, this message translates to:
  /// **'No lectures this day'**
  String get timetableEmptyDay;

  /// Empty timetable, week view.
  ///
  /// In en, this message translates to:
  /// **'No lectures this week'**
  String get timetableEmptyWeek;

  /// Message of an empty timetable.
  ///
  /// In en, this message translates to:
  /// **'The lectures of the courses you are enrolled in will appear here.'**
  String get timetableEmptyMessage;

  /// Banner above a timetable shown without network; date is the date and time of the last synchronisation.
  ///
  /// In en, this message translates to:
  /// **'Offline – timetable from {date}. It may be out of date.'**
  String timetableOffline(String date);

  /// Banner above a timetable shown without network, when the date of the last synchronisation is unknown.
  ///
  /// In en, this message translates to:
  /// **'Offline – this timetable may be out of date.'**
  String get timetableOfflineUnknownDate;

  /// Timetable error, unexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not load your timetable. Please try again.'**
  String get timetableErrorLoad;

  /// Status badge of a lecture.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get lectureStatusScheduled;

  /// Status badge of a lecture that was moved.
  ///
  /// In en, this message translates to:
  /// **'Moved'**
  String get lectureStatusMoved;

  /// Status badge of a cancelled lecture.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get lectureStatusCancelled;

  /// Title of the lecture details screen.
  ///
  /// In en, this message translates to:
  /// **'Lecture'**
  String get lectureDetailsTitle;

  /// Title when a lecture cannot be shown.
  ///
  /// In en, this message translates to:
  /// **'Lecture not found'**
  String get lectureNotFoundTitle;

  /// Message when a lecture does not exist or is not visible to the user.
  ///
  /// In en, this message translates to:
  /// **'This lecture could not be found. It may have been removed, or it is not part of your courses.'**
  String get lectureErrorNotFound;

  /// Lecture details error, unexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not load this lecture. Please try again.'**
  String get lectureErrorLoad;

  /// Notice on a cancelled lecture.
  ///
  /// In en, this message translates to:
  /// **'This lecture is cancelled'**
  String get lectureCancelledTitle;

  /// Cancelled lecture without a reason.
  ///
  /// In en, this message translates to:
  /// **'No reason was given.'**
  String get lectureCancelledNoReason;

  /// Notice on a moved lecture.
  ///
  /// In en, this message translates to:
  /// **'This lecture was moved'**
  String get lectureMovedTitle;

  /// Former date of a moved lecture.
  ///
  /// In en, this message translates to:
  /// **'Previously: {date}'**
  String lectureMovedPrevious(String date);

  /// Former time and room of a moved lecture.
  ///
  /// In en, this message translates to:
  /// **'{time} · {room}'**
  String lectureMovedPreviousTimeAndRoom(String time, String room);

  /// Moved lecture whose former details are missing.
  ///
  /// In en, this message translates to:
  /// **'Its previous time and room are not known.'**
  String get lectureMovedUnknown;

  /// Label of the date of a lecture.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get lectureDateLabel;

  /// Label of the time of a lecture.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get lectureTimeLabel;

  /// Label of the room of a lecture.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get lectureRoomLabel;

  /// Label of the professor of a lecture.
  ///
  /// In en, this message translates to:
  /// **'Professor'**
  String get lectureProfessorLabel;

  /// Title of the schedule lecture screen.
  ///
  /// In en, this message translates to:
  /// **'Schedule a lecture'**
  String get scheduleLectureTitle;

  /// The professor teaches no course.
  ///
  /// In en, this message translates to:
  /// **'No course to schedule'**
  String get scheduleLectureNoCoursesTitle;

  /// The professor teaches no course.
  ///
  /// In en, this message translates to:
  /// **'You do not teach any course yet. Ask an administrator to add you as a professor of a course.'**
  String get scheduleLectureNoCoursesMessage;

  /// Course field of the schedule lecture form.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get scheduleLectureCourseLabel;

  /// No course chosen in the schedule lecture form.
  ///
  /// In en, this message translates to:
  /// **'Please choose a course.'**
  String get scheduleLectureCourseRequired;

  /// Title field of the schedule lecture form.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get scheduleLectureTitleLabel;

  /// Example of a lecture title.
  ///
  /// In en, this message translates to:
  /// **'e.g. Introduction to Flutter'**
  String get scheduleLectureTitleHint;

  /// Example of a room.
  ///
  /// In en, this message translates to:
  /// **'e.g. Amphi Turing'**
  String get scheduleLectureRoomHint;

  /// No room typed in the schedule lecture form.
  ///
  /// In en, this message translates to:
  /// **'Please enter a room.'**
  String get scheduleLectureRoomRequired;

  /// Start time field of the schedule lecture form.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get scheduleLectureStartsAt;

  /// End time field of the schedule lecture form.
  ///
  /// In en, this message translates to:
  /// **'Ends at'**
  String get scheduleLectureEndsAt;

  /// Button of the schedule lecture form.
  ///
  /// In en, this message translates to:
  /// **'Schedule lecture'**
  String get scheduleLectureSubmit;

  /// Title once a lecture is scheduled.
  ///
  /// In en, this message translates to:
  /// **'Lecture scheduled'**
  String get scheduleLectureSuccessTitle;

  /// Message once a lecture is scheduled.
  ///
  /// In en, this message translates to:
  /// **'Students enrolled in this course will see it in their timetable.'**
  String get scheduleLectureSuccessMessage;

  /// Button showing the empty form again.
  ///
  /// In en, this message translates to:
  /// **'Schedule another lecture'**
  String get scheduleLectureAnother;

  /// The end time is not after the start time.
  ///
  /// In en, this message translates to:
  /// **'The lecture must end after it starts.'**
  String get scheduleLectureErrorEndBeforeStart;

  /// The professor does not teach the course.
  ///
  /// In en, this message translates to:
  /// **'You can only schedule lectures for the courses you teach.'**
  String get scheduleLectureErrorNotProfessor;

  /// Schedule lecture error while loading the courses, unexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not load your courses. Please try again.'**
  String get scheduleLectureErrorLoadCourses;

  /// Schedule lecture error, unexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not schedule the lecture. Please try again.'**
  String get scheduleLectureErrorSchedule;

  /// Title of the screen where a professor opens attendance and shows the QR code.
  ///
  /// In en, this message translates to:
  /// **'Attendance session'**
  String get attendanceSessionTitle;

  /// Title of the screen where a student scans the attendance QR code.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get attendanceScanTitle;

  /// Title of the attendance statistics screen.
  ///
  /// In en, this message translates to:
  /// **'Attendance dashboard'**
  String get attendanceDashboardTitle;

  /// Title of the screen with the student's own attendance.
  ///
  /// In en, this message translates to:
  /// **'My attendance'**
  String get myAttendanceTitle;

  /// Title of the course management screen.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get coursesTitle;

  /// Button opening the form to create a course.
  ///
  /// In en, this message translates to:
  /// **'Add course'**
  String get coursesAdd;

  /// Title shown when the course catalogue is empty.
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get coursesEmptyTitle;

  /// Message shown when the course catalogue is empty.
  ///
  /// In en, this message translates to:
  /// **'Add the first course of the catalogue.'**
  String get coursesEmptyMessage;

  /// Second line of a course in the list: its code and its semester.
  ///
  /// In en, this message translates to:
  /// **'{code} · {semester}'**
  String coursesTileSubtitle(String code, String semester);

  /// Tooltip of the button editing a course.
  ///
  /// In en, this message translates to:
  /// **'Edit {code}'**
  String coursesEditTooltip(String code);

  /// Tooltip of the button deleting a course.
  ///
  /// In en, this message translates to:
  /// **'Delete {code}'**
  String coursesDeleteTooltip(String code);

  /// Tooltip of the button opening the teachers of a course.
  ///
  /// In en, this message translates to:
  /// **'Manage teachers for {code}'**
  String coursesManageTeachersTooltip(String code);

  /// Tooltip of the button opening the students of a course.
  ///
  /// In en, this message translates to:
  /// **'Manage students for {code}'**
  String coursesManageStudentsTooltip(String code);

  /// Title of the screen listing the professors and students of a course.
  ///
  /// In en, this message translates to:
  /// **'Members of {courseId}'**
  String courseMembersTitle(String courseId);

  /// Title of the dialog confirming the deletion of a course.
  ///
  /// In en, this message translates to:
  /// **'Delete course?'**
  String get coursesDeleteDialogTitle;

  /// Message of the dialog confirming the deletion of a course.
  ///
  /// In en, this message translates to:
  /// **'{name} ({code}) and its enrolments will be permanently deleted.'**
  String coursesDeleteDialogMessage(String name, String code);

  /// Confirm button of the dialog deleting a course.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get coursesDeleteConfirm;

  /// Snackbar shown once a course is deleted.
  ///
  /// In en, this message translates to:
  /// **'{code} deleted.'**
  String coursesDeleted(String code);

  /// The list of courses failed to load.
  ///
  /// In en, this message translates to:
  /// **'Could not load the courses. Please try again.'**
  String get coursesErrorLoad;

  /// Creating a course failed for an unexpected reason.
  ///
  /// In en, this message translates to:
  /// **'Could not create the course. Please try again.'**
  String get coursesErrorCreate;

  /// Saving the changes of a course failed for an unexpected reason.
  ///
  /// In en, this message translates to:
  /// **'Could not save the course. Please try again.'**
  String get coursesErrorSave;

  /// Deleting a course failed for an unexpected reason.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the course. Please try again.'**
  String get coursesErrorDelete;

  /// The course was deleted by someone else in the meantime.
  ///
  /// In en, this message translates to:
  /// **'This course no longer exists. Refresh the list.'**
  String get coursesErrorNotFound;

  /// A required field of the course is empty.
  ///
  /// In en, this message translates to:
  /// **'A course needs a name, a code and a semester.'**
  String get coursesErrorInvalid;

  /// Another course already uses this code.
  ///
  /// In en, this message translates to:
  /// **'A course with this code already exists.'**
  String get coursesErrorCodeTaken;

  /// Title of the dialog assigning professors to a course.
  ///
  /// In en, this message translates to:
  /// **'Teachers · {code}'**
  String courseTeachersTitle(String code);

  /// Search field of the teachers dialog.
  ///
  /// In en, this message translates to:
  /// **'Search teachers by name or email'**
  String get courseTeachersSearch;

  /// No professor account exists.
  ///
  /// In en, this message translates to:
  /// **'No teachers found'**
  String get courseTeachersEmptyTitle;

  /// No professor account exists.
  ///
  /// In en, this message translates to:
  /// **'There are no professor accounts to assign.'**
  String get courseTeachersEmptyMessage;

  /// Teachers dialog error while loading, unexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not load the professors. Please try again.'**
  String get courseTeachersErrorLoad;

  /// Teachers dialog error while assigning or removing, unexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not update the teachers of the course. Please try again.'**
  String get courseTeachersErrorUpdate;

  /// Title of the dialog enrolling students in a course.
  ///
  /// In en, this message translates to:
  /// **'Students · {code}'**
  String courseStudentsTitle(String code);

  /// Search field of the students dialog.
  ///
  /// In en, this message translates to:
  /// **'Search students by name or email'**
  String get courseStudentsSearch;

  /// No student account exists.
  ///
  /// In en, this message translates to:
  /// **'No students found'**
  String get courseStudentsEmptyTitle;

  /// No student account exists.
  ///
  /// In en, this message translates to:
  /// **'There are no student accounts to enrol.'**
  String get courseStudentsEmptyMessage;

  /// Students dialog error while loading, unexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not load the students. Please try again.'**
  String get courseStudentsErrorLoad;

  /// Students dialog error while enrolling or removing, unexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not update the enrolments of the course. Please try again.'**
  String get courseStudentsErrorUpdate;

  /// The search of the teachers or students dialog finds nobody.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get courseMembersNoMatchTitle;

  /// The search of the teachers or students dialog finds nobody.
  ///
  /// In en, this message translates to:
  /// **'Try a different name or email.'**
  String get courseMembersNoMatchMessage;

  /// Title of the form creating a course.
  ///
  /// In en, this message translates to:
  /// **'New course'**
  String get courseFormNewTitle;

  /// Title of the form editing a course.
  ///
  /// In en, this message translates to:
  /// **'Edit course'**
  String get courseFormEditTitle;

  /// Label of the course name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get courseFormNameLabel;

  /// Example course name shown in the empty name field.
  ///
  /// In en, this message translates to:
  /// **'Mobile Application Development'**
  String get courseFormNameHint;

  /// Label of the official course code field (e.g. CS302).
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get courseFormCodeLabel;

  /// Example course code shown in the empty code field.
  ///
  /// In en, this message translates to:
  /// **'CS302'**
  String get courseFormCodeHint;

  /// Label of the semester field of the course form.
  ///
  /// In en, this message translates to:
  /// **'Semester'**
  String get courseFormSemesterLabel;

  /// Marks the semester running today in the list of semesters.
  ///
  /// In en, this message translates to:
  /// **'{semester} (current)'**
  String courseFormSemesterCurrent(String semester);

  /// Validation error of an empty required field.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get courseFormRequired;

  /// Button of the form creating a course.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get courseFormCreate;

  /// Button of the form editing a course.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get courseFormSave;

  /// The fall (winter) semester, which starts in [startYear] and ends in [endYear] (academic year startYear/endYear).
  ///
  /// In en, this message translates to:
  /// **'Fall {startYear}'**
  String semesterFall(String startYear, String endYear);

  /// The spring (summer) semester of the academic year startYear/endYear; it runs in [endYear].
  ///
  /// In en, this message translates to:
  /// **'Spring {endYear}'**
  String semesterSpring(String startYear, String endYear);

  /// Title of the settings screen, and tooltip of the button opening it.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Heading of the language section of the settings.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// Language option: follow the language of the device.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// Explains the System default language option.
  ///
  /// In en, this message translates to:
  /// **'Follows the language of your device'**
  String get settingsLanguageSystemSubtitle;

  /// Name of the Croatian language, always written in Croatian. Do not translate.
  ///
  /// In en, this message translates to:
  /// **'Hrvatski'**
  String get languageNameCroatian;

  /// Name of the English language, always written in English. Do not translate.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEnglish;

  /// Instruction above the professor's lectures of the day.
  ///
  /// In en, this message translates to:
  /// **'Choose the lecture to take attendance for.'**
  String get attendanceSessionChooseLecture;

  /// The professor gives no lecture today.
  ///
  /// In en, this message translates to:
  /// **'No lecture today'**
  String get attendanceSessionNoLectureTitle;

  /// Explains why no lecture is listed.
  ///
  /// In en, this message translates to:
  /// **'You can take attendance for the lectures you give today.'**
  String get attendanceSessionNoLectureMessage;

  /// Shown while the attendance session is open.
  ///
  /// In en, this message translates to:
  /// **'Attendance is open'**
  String get attendanceSessionOpenTitle;

  /// When the attendance session was opened.
  ///
  /// In en, this message translates to:
  /// **'Opened at {time}'**
  String attendanceSessionOpenedAt(String time);

  /// Seconds until the attendance QR code changes.
  ///
  /// In en, this message translates to:
  /// **'New code in {seconds} s'**
  String attendanceQrCountdown(int seconds);

  /// Attendance QR code load failure.
  ///
  /// In en, this message translates to:
  /// **'Could not load the QR code. Please try again.'**
  String get attendanceQrError;

  /// Explains what an open session means.
  ///
  /// In en, this message translates to:
  /// **'Students can check in until you close the session.'**
  String get attendanceSessionOpenHint;

  /// Button that closes the attendance session.
  ///
  /// In en, this message translates to:
  /// **'Close session'**
  String get attendanceSessionClose;

  /// Title of the dialog confirming that the session is closed.
  ///
  /// In en, this message translates to:
  /// **'Close the session?'**
  String get attendanceSessionCloseConfirmTitle;

  /// Consequence of closing the session.
  ///
  /// In en, this message translates to:
  /// **'Students will no longer be able to check in.'**
  String get attendanceSessionCloseConfirmMessage;

  /// Confirms closing the session.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get attendanceSessionCloseConfirm;

  /// Shown once the attendance session is closed.
  ///
  /// In en, this message translates to:
  /// **'Session closed'**
  String get attendanceSessionClosedTitle;

  /// Goes back to the list of the professor's lectures.
  ///
  /// In en, this message translates to:
  /// **'Back to my lectures'**
  String get attendanceSessionBackToLectures;

  /// The professor's lectures failed to load.
  ///
  /// In en, this message translates to:
  /// **'Could not load your lectures. Please try again.'**
  String get attendanceSessionErrorLoad;

  /// The attendance session could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Could not open the session. Please try again.'**
  String get attendanceSessionErrorOpen;

  /// The attendance session could not be closed.
  ///
  /// In en, this message translates to:
  /// **'Could not close the session. Please try again.'**
  String get attendanceSessionErrorClose;

  /// The lecture is given by another professor.
  ///
  /// In en, this message translates to:
  /// **'You can only take attendance for your own lectures.'**
  String get attendanceSessionErrorNotProfessor;

  /// Attendance cannot be taken for a cancelled lecture.
  ///
  /// In en, this message translates to:
  /// **'This lecture is cancelled.'**
  String get attendanceSessionErrorCancelled;

  /// Title of the explanation shown before the system location request.
  ///
  /// In en, this message translates to:
  /// **'Your location is needed'**
  String get checkInLocationExplanationTitle;

  /// Explains why the location is needed, before the system request.
  ///
  /// In en, this message translates to:
  /// **'To confirm your attendance, UniConnect checks that you are at the faculty. Your location is read only while you check in, never in the background. On the next screen, allow the precise location.'**
  String get checkInLocationExplanationMessage;

  /// Button that shows the system location request.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get checkInLocationContinue;

  /// Title shown when the location does not allow the check-in.
  ///
  /// In en, this message translates to:
  /// **'Check-in not possible'**
  String get checkInLocationRefusedTitle;

  /// Button opening the permissions of the app.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get checkInLocationOpenAppSettings;

  /// Button opening the location settings of the device.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get checkInLocationOpenDeviceSettings;

  /// The student denied the location permission.
  ///
  /// In en, this message translates to:
  /// **'Without your location, UniConnect cannot confirm that you are at the faculty. Try again and allow access to the location.'**
  String get checkInLocationErrorDenied;

  /// The location permission is permanently denied.
  ///
  /// In en, this message translates to:
  /// **'Access to the location is blocked for UniConnect. Allow it in the app settings, then try again.'**
  String get checkInLocationErrorBlocked;

  /// Only the approximate location is granted.
  ///
  /// In en, this message translates to:
  /// **'Your approximate location is not enough to confirm that you are at the faculty. Allow the precise location, then try again.'**
  String get checkInLocationErrorApproximate;

  /// The location is turned off on the device.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on your device. Turn it on, then try again.'**
  String get checkInLocationErrorDisabled;

  /// No recent position was obtained in time.
  ///
  /// In en, this message translates to:
  /// **'Your position could not be found. Move closer to a window or go outside, then try again.'**
  String get checkInLocationErrorUnavailable;

  /// The margin of error is larger than the allowed radius. The values include the unit.
  ///
  /// In en, this message translates to:
  /// **'Your position is not accurate enough: the margin of error is about {accuracy}, more than the allowed radius of {radius}. Move closer to a window or go outside, then try again.'**
  String checkInLocationErrorInaccurate(String accuracy, String radius);

  /// The device did not report the accuracy of the position.
  ///
  /// In en, this message translates to:
  /// **'The accuracy of your position is unknown, so it cannot be verified. Please try again.'**
  String get checkInLocationErrorAccuracyUnknown;

  /// The student is outside the faculty area. The values include the unit.
  ///
  /// In en, this message translates to:
  /// **'You are outside the faculty area: about {distance} from its center, and the allowed radius is {radius}. Your attendance was not recorded.'**
  String checkInLocationErrorOutside(String distance, String radius);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hr':
      return AppLocalizationsHr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
