import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/features/home/domain/entities/welcome_item.dart';

/// Translated title and description of the built-in [WelcomeItem]s, found
/// by id. An unknown item (e.g. added later on the backend) keeps its own
/// texts.
extension WelcomeItemTexts on AppLocalizations {
  ({String title, String description}) welcomeItemTexts(WelcomeItem item) {
    return switch (item.id) {
      'student-timetable' => (
        title: homeItemStudentTimetableTitle,
        description: homeItemStudentTimetableDescription,
      ),
      'student-check-in' => (
        title: homeItemStudentCheckInTitle,
        description: homeItemStudentCheckInDescription,
      ),
      'student-attendance' => (
        title: homeItemStudentAttendanceTitle,
        description: homeItemStudentAttendanceDescription,
      ),
      'professor-timetable' => (
        title: homeItemProfessorTimetableTitle,
        description: homeItemProfessorTimetableDescription,
      ),
      'professor-schedule-lecture' => (
        title: homeItemProfessorScheduleLectureTitle,
        description: homeItemProfessorScheduleLectureDescription,
      ),
      'professor-session' => (
        title: homeItemProfessorSessionTitle,
        description: homeItemProfessorSessionDescription,
      ),
      'professor-dashboard' => (
        title: homeItemProfessorDashboardTitle,
        description: homeItemProfessorDashboardDescription,
      ),
      'admin-courses' => (
        title: homeItemAdminCoursesTitle,
        description: homeItemAdminCoursesDescription,
      ),
      'admin-timetable' => (
        title: homeItemAdminTimetableTitle,
        description: homeItemAdminTimetableDescription,
      ),
      'admin-attendance' => (
        title: homeItemAdminAttendanceTitle,
        description: homeItemAdminAttendanceDescription,
      ),
      _ => (title: item.title, description: item.description),
    };
  }
}
