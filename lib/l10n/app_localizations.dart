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

  /// Title of the screen of one lecture.
  ///
  /// In en, this message translates to:
  /// **'Lecture {lectureId}'**
  String lectureTitle(String lectureId);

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
