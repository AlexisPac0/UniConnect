import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timetable_grid_view/timetable_grid_view.dart';
import 'package:timetable_list_view/timetable_list_view.dart';
import 'package:timetable_view_core/timetable_view_core.dart';
import 'package:uniconnect/core/l10n/locale_controller.dart';
import 'package:uniconnect/core/l10n/locale_preference_store.dart';
import 'package:uniconnect/core/network/connectivity_monitor.dart';
import 'package:uniconnect/core/router/app_router.dart';
import 'package:uniconnect/core/session/app_session.dart';
import 'package:uniconnect/core/session/user_role.dart';
import 'package:uniconnect/features/attendance/data/datasources/attendance_record_data_source.dart';
import 'package:uniconnect/features/attendance/data/datasources/attendance_session_data_source.dart';
import 'package:uniconnect/features/attendance/data/repositories/attendance_record_repository_impl.dart';
import 'package:uniconnect/features/attendance/data/repositories/attendance_session_repository_impl.dart';
import 'package:uniconnect/features/attendance/domain/entities/attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_record_repository.dart';
import 'package:uniconnect/features/attendance/domain/repositories/attendance_session_repository.dart';
import 'package:uniconnect/features/attendance/domain/usecases/close_attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/usecases/correct_attendance.dart';
import 'package:uniconnect/features/attendance/domain/usecases/get_attendance_session_secret.dart';
import 'package:uniconnect/features/attendance/domain/usecases/open_attendance_session.dart';
import 'package:uniconnect/features/attendance/domain/usecases/watch_live_attendance.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/attendance_session_cubit.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/live_attendance_cubit.dart';
import 'package:uniconnect/features/auth/data/datasources/auth_data_source.dart';
import 'package:uniconnect/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:uniconnect/features/auth/domain/repositories/auth_repository.dart';
import 'package:uniconnect/features/auth/domain/usecases/send_password_reset_email.dart';
import 'package:uniconnect/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:uniconnect/features/auth/domain/usecases/sign_out.dart';
import 'package:uniconnect/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:uniconnect/features/auth/presentation/cubit/login_cubit.dart';
import 'package:uniconnect/features/auth/presentation/cubit/password_reset_cubit.dart';
import 'package:uniconnect/features/auth/presentation/cubit/sign_out_cubit.dart';
import 'package:uniconnect/features/courses/data/datasources/course_data_source.dart';
import 'package:uniconnect/features/courses/data/repositories/course_repository_impl.dart';
import 'package:uniconnect/features/courses/domain/repositories/course_repository.dart';
import 'package:uniconnect/features/courses/domain/usecases/create_course.dart';
import 'package:uniconnect/features/courses/domain/usecases/delete_course.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_courses.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_enrolled_student_ids.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_professors.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_students.dart';
import 'package:uniconnect/features/courses/domain/usecases/set_course_professor.dart';
import 'package:uniconnect/features/courses/domain/usecases/set_course_student.dart';
import 'package:uniconnect/features/courses/domain/usecases/update_course.dart';
import 'package:uniconnect/features/courses/presentation/cubit/course_students_cubit.dart';
import 'package:uniconnect/features/courses/presentation/cubit/course_teachers_cubit.dart';
import 'package:uniconnect/features/courses/presentation/cubit/courses_cubit.dart';
import 'package:uniconnect/features/home/data/datasources/home_data_source.dart';
import 'package:uniconnect/features/home/data/repositories/home_repository_impl.dart';
import 'package:uniconnect/features/home/domain/repositories/home_repository.dart';
import 'package:uniconnect/features/home/domain/usecases/get_welcome_items.dart';
import 'package:uniconnect/features/home/presentation/cubit/home_cubit.dart';
import 'package:uniconnect/features/notifications/data/datasources/fcm_token_data_source.dart';
import 'package:uniconnect/features/notifications/data/datasources/push_notification_data_source.dart';
import 'package:uniconnect/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:uniconnect/features/notifications/domain/repositories/notification_repository.dart';
import 'package:uniconnect/features/notifications/domain/usecases/get_initial_lecture_notification.dart';
import 'package:uniconnect/features/notifications/domain/usecases/register_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/save_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/unregister_fcm_token.dart';
import 'package:uniconnect/features/notifications/domain/usecases/watch_fcm_token_refresh.dart';
import 'package:uniconnect/features/notifications/domain/usecases/watch_lecture_notification_taps.dart';
import 'package:uniconnect/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:uniconnect/features/profile/data/datasources/user_profile_data_source.dart';
import 'package:uniconnect/features/profile/data/repositories/user_profile_repository_impl.dart';
import 'package:uniconnect/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:uniconnect/features/profile/domain/usecases/get_user_profile.dart';
import 'package:uniconnect/features/profile/presentation/session/session_controller.dart';
import 'package:uniconnect/features/timetable/data/datasources/lecture_data_source.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_data_source.dart';
import 'package:uniconnect/features/timetable/data/datasources/timetable_sync_store.dart';
import 'package:uniconnect/features/timetable/data/repositories/lecture_repository_impl.dart';
import 'package:uniconnect/features/timetable/data/repositories/timetable_repository_impl.dart';
import 'package:uniconnect/features/timetable/domain/repositories/lecture_repository.dart';
import 'package:uniconnect/features/timetable/domain/repositories/timetable_repository.dart';
import 'package:uniconnect/features/timetable/domain/usecases/cancel_lecture.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_lecture_details.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_professor_lectures.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_student_lectures.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_student_timetable.dart';
import 'package:uniconnect/features/timetable/domain/usecases/get_taught_courses.dart';
import 'package:uniconnect/features/timetable/domain/usecases/move_lecture.dart';
import 'package:uniconnect/features/timetable/domain/usecases/schedule_lecture.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/lecture_details_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/schedule_lecture_cubit.dart';
import 'package:uniconnect/features/timetable/presentation/cubit/timetable_cubit.dart';

/// Global service locator.
///
/// Every dependency of the app is registered here, in one place, so that the
/// object graph is easy to read and to replace in tests. This file (with
/// `core/router`) is the composition root: it is the only place outside a
/// feature allowed to import that feature's `data` layer.
final GetIt getIt = GetIt.instance;

/// Registers all dependencies. Must be called once before `runApp`.
///
/// Every registration is lazy: nothing is created, and Firebase is not
/// touched, until a dependency is first requested.
void configureDependencies() {
  _registerCore();
  _registerAuthFeature();
  _registerHomeFeature();
  _registerProfileFeature();
  _registerCoursesFeature();
  _registerTimetableFeature();
  _registerAttendanceFeature();
  _registerTimetableViews();
  _registerNotificationsFeature();
}

/// [FirebaseFirestore] is registered once and injected everywhere: its
/// settings must be set before its first use. The persistence is enabled
/// explicitly because its default depends on the platform, and the offline
/// timetable is read from this cache.
void _registerCore() {
  getIt
    ..registerLazySingleton(AppSession.new)
    ..registerLazySingleton<FirebaseFirestore>(
      () =>
          FirebaseFirestore.instance
            ..settings = const Settings(persistenceEnabled: true),
    )
    ..registerLazySingleton<ConnectivityMonitor>(
      () => ConnectivityPlusMonitor(Connectivity()),
    )
    ..registerLazySingleton<LocalePreferenceStore>(
      () => SharedPreferencesLocalePreferenceStore(SharedPreferencesAsync()),
    )
    ..registerLazySingleton(
      () => LocaleController(getIt()),
      dispose: (controller) => controller.dispose(),
    )
    ..registerLazySingleton<GoRouter>(() => createAppRouter(getIt()));
}

/// Lifetimes:
/// - data sources, repositories and use cases are stateless: lazy singletons;
/// - cubits hold screen state: factories (a new instance per screen).
void _registerAuthFeature() {
  getIt
    ..registerLazySingleton<AuthDataSource>(
      () => FirebaseAuthDataSource(FirebaseAuth.instance),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt()))
    ..registerLazySingleton(() => SignInWithEmail(getIt()))
    ..registerLazySingleton(
      () => SignOut(
        getIt(),
        onBeforeSignOut: () async {
          final state = getIt<AppSession>().state;
          if (state is SessionSignedIn) {
            await getIt<UnregisterFcmToken>()(state.userId);
          }
        },
      ),
    )
    ..registerLazySingleton(() => WatchAuthState(getIt()))
    ..registerLazySingleton(() => SendPasswordResetEmail(getIt()))
    ..registerFactory(() => LoginCubit(getIt()))
    ..registerFactory(() => SignOutCubit(getIt()))
    ..registerFactory(() => PasswordResetCubit(getIt()));
}

void _registerHomeFeature() {
  getIt
    ..registerLazySingleton<HomeDataSource>(InMemoryHomeDataSource.new)
    ..registerLazySingleton<HomeRepository>(() => HomeRepositoryImpl(getIt()))
    ..registerLazySingleton(() => GetWelcomeItems(getIt()))
    ..registerFactory(() => HomeCubit(getIt()));
}

/// [FirebaseFirestore] is only created the first time the profile is
/// requested. [SessionController] is started by `main`, never by the tests.
void _registerProfileFeature() {
  getIt
    ..registerLazySingleton<UserProfileDataSource>(
      () => FirestoreUserProfileDataSource(getIt()),
    )
    ..registerLazySingleton<UserProfileRepository>(
      () => UserProfileRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => GetUserProfile(getIt()))
    ..registerLazySingleton(
      () => SessionController(
        watchAuthState: getIt(),
        getUserProfile: getIt(),
        signOut: getIt(),
        session: getIt(),
      ),
      dispose: (controller) => controller.dispose(),
    );
}

void _registerCoursesFeature() {
  getIt
    ..registerLazySingleton<CourseDataSource>(
      () => FirestoreCourseDataSource(getIt()),
    )
    ..registerLazySingleton<CourseRepository>(
      () => CourseRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => GetCourses(getIt()))
    ..registerLazySingleton(() => CreateCourse(getIt()))
    ..registerLazySingleton(() => UpdateCourse(getIt()))
    ..registerLazySingleton(() => DeleteCourse(getIt()))
    ..registerLazySingleton(() => GetProfessors(getIt()))
    ..registerLazySingleton(() => GetStudents(getIt()))
    ..registerLazySingleton(() => GetEnrolledStudentIds(getIt()))
    ..registerLazySingleton(() => SetCourseProfessor(getIt()))
    ..registerLazySingleton(() => SetCourseStudent(getIt()))
    ..registerFactory(
      () => CoursesCubit(
        getCourses: getIt(),
        createCourse: getIt(),
        updateCourse: getIt(),
        deleteCourse: getIt(),
      ),
    )
    ..registerFactoryParam<CourseTeachersCubit, String, void>(
      (courseId, _) => CourseTeachersCubit(
        getProfessors: getIt(),
        setCourseProfessor: getIt(),
        courseId: courseId,
      ),
    )
    ..registerFactoryParam<CourseStudentsCubit, String, void>(
      (courseId, _) => CourseStudentsCubit(
        getStudents: getIt(),
        getEnrolledStudentIds: getIt(),
        setCourseStudent: getIt(),
        courseId: courseId,
      ),
    );
}

/// The timetable cubit takes the id of the signed-in student:
/// `getIt<TimetableCubit>(param1: studentId)`. The schedule lecture cubit
/// reads the signed-in professor from the [AppSession].
void _registerTimetableFeature() {
  getIt
    ..registerLazySingleton<TimetableDataSource>(
      () => FirestoreTimetableDataSource(getIt()),
    )
    ..registerLazySingleton<TimetableSyncStore>(
      () => SharedPreferencesTimetableSyncStore(SharedPreferencesAsync()),
    )
    ..registerLazySingleton<TimetableRepository>(
      () => TimetableRepositoryImpl(getIt(), getIt()),
    )
    ..registerLazySingleton(() => GetStudentTimetable(getIt()))
    ..registerLazySingleton(() => GetStudentLectures(getIt()))
    ..registerLazySingleton(() => GetProfessorLectures(getIt()))
    ..registerLazySingleton(() => GetLectureDetails(getIt()))
    ..registerLazySingleton(() => MoveLecture(getIt()))
    ..registerLazySingleton(() => CancelLecture(getIt()))
    ..registerFactoryParam<TimetableCubit, String, UserRole>(
      (userId, role) => TimetableCubit(
        getStudentTimetable: getIt(),
        getProfessorLectures: getIt(),
        moveLecture: getIt(),
        cancelLecture: getIt(),
        connectivity: getIt(),
        userId: userId,
        role: role,
      ),
    )
    ..registerFactory(() => LectureDetailsCubit(getIt()))
    ..registerLazySingleton<LectureDataSource>(
      () => FirestoreLectureDataSource(getIt()),
    )
    ..registerLazySingleton<LectureRepository>(
      () => LectureRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => GetTaughtCourses(getIt()))
    ..registerLazySingleton(() => ScheduleLecture(getIt()))
    ..registerFactory(
      () => ScheduleLectureCubit(
        getTaughtCourses: getIt(),
        scheduleLecture: getIt(),
        session: getIt(),
      ),
    );
}

/// The views of the timetable screen, in the order of its view picker; the
/// first one is the default. This is the only place that knows the view
/// packages: to add a view, add its package to `pubspec.yaml` and its
/// layout to this list (see "Timetable views" in docs/architecture.md).
void _registerTimetableViews() {
  getIt.registerLazySingleton(
    () =>
        TimetableLayouts(const [ListTimetableLayout(), GridTimetableLayout()]),
  );
}

void _registerNotificationsFeature() {
  getIt
    ..registerLazySingleton<PushNotificationDataSource>(
      () => FirebasePushNotificationDataSource(FirebaseMessaging.instance),
    )
    ..registerLazySingleton<FcmTokenDataSource>(
      () => FirestoreFcmTokenDataSource(getIt()),
    )
    ..registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(
        pushDataSource: getIt(),
        tokenDataSource: getIt(),
      ),
    )
    ..registerLazySingleton(() => RegisterFcmToken(getIt()))
    ..registerLazySingleton(() => SaveFcmToken(getIt()))
    ..registerLazySingleton(() => UnregisterFcmToken(getIt()))
    ..registerLazySingleton(() => WatchFcmTokenRefresh(getIt()))
    ..registerLazySingleton(() => GetInitialLectureNotification(getIt()))
    ..registerLazySingleton(() => WatchLectureNotificationTaps(getIt()))
    ..registerLazySingleton(
      () => NotificationController(
        session: getIt(),
        router: getIt(),
        registerFcmToken: getIt(),
        saveFcmToken: getIt(),
        watchFcmTokenRefresh: getIt(),
        getInitialLectureNotification: getIt(),
        watchLectureNotificationTaps: getIt(),
      ),
      dispose: (controller) => controller.dispose(),
    );
}

/// The attendance session cubit reads the signed-in professor from the
/// [AppSession].
void _registerAttendanceFeature() {
  getIt
    ..registerLazySingleton<AttendanceSessionDataSource>(
      () => FirestoreAttendanceSessionDataSource(getIt()),
    )
    ..registerLazySingleton<AttendanceSessionRepository>(
      () => AttendanceSessionRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => OpenAttendanceSession(getIt()))
    ..registerLazySingleton(() => CloseAttendanceSession(getIt()))
    ..registerLazySingleton(() => GetAttendanceSessionSecret(getIt()))
    ..registerFactory(
      () => AttendanceSessionCubit(
        getProfessorLectures: getIt(),
        openAttendanceSession: getIt(),
        closeAttendanceSession: getIt(),
        getAttendanceSessionSecret: getIt(),
        session: getIt(),
      ),
    )
    ..registerLazySingleton<AttendanceRecordDataSource>(
      () => FirestoreAttendanceRecordDataSource(getIt()),
    )
    ..registerLazySingleton<AttendanceRecordRepository>(
      () => AttendanceRecordRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => WatchLiveAttendance(getIt()))
    ..registerLazySingleton(() => CorrectAttendance(getIt()))
    ..registerFactoryParam<LiveAttendanceCubit, AttendanceSession, void>(
      (attendanceSession, _) => LiveAttendanceCubit(
        watchLiveAttendance: getIt(),
        correctAttendance: getIt(),
        session: getIt(),
        attendanceSession: attendanceSession,
      ),
    );
}
