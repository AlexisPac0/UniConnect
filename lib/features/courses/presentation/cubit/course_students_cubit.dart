import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_enrolled_student_ids.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_students.dart';
import 'package:uniconnect/features/courses/domain/usecases/set_course_student.dart';
import 'package:uniconnect/features/profile/domain/entities/user_profile.dart';

part 'course_students_state.dart';

/// State and actions for enrolling students in a single course.
class CourseStudentsCubit extends Cubit<CourseStudentsState> {
  CourseStudentsCubit({
    required GetStudents getStudents,
    required GetEnrolledStudentIds getEnrolledStudentIds,
    required SetCourseStudent setCourseStudent,
    required this.courseId,
  }) : _getStudents = getStudents,
       _getEnrolledStudentIds = getEnrolledStudentIds,
       _setCourseStudent = setCourseStudent,
       super(const CourseStudentsLoading());

  final GetStudents _getStudents;
  final GetEnrolledStudentIds _getEnrolledStudentIds;
  final SetCourseStudent _setCourseStudent;
  final String courseId;

  Future<void> load() async {
    emit(const CourseStudentsLoading());
    final studentsResult = await _getStudents(const NoParams());
    if (isClosed) return;
    late final List<UserProfile> students;
    switch (studentsResult) {
      case Success(:final value):
        students = value;
      case Failure(:final failure):
        emit(CourseStudentsError(failure));
        return;
    }

    final enrolledIdsResult = await _getEnrolledStudentIds(courseId);
    if (isClosed) return;
    emit(switch (enrolledIdsResult) {
      Success(:final value) => CourseStudentsLoaded(
        students: students,
        enrolledStudentIds: value.toSet(),
      ),
      Failure(:final failure) => CourseStudentsError(failure),
    });
  }

  Future<AppFailure?> setAssigned(UserProfile student, bool assigned) async {
    final current = state;
    if (current is! CourseStudentsLoaded ||
        current.busyStudentIds.contains(student.id)) {
      return null;
    }
    emit(
      current.copyWith(
        busyStudentIds: {...current.busyStudentIds, student.id},
        clearError: true,
      ),
    );

    final result = await _setCourseStudent(
      SetCourseStudentParams(
        courseId: courseId,
        studentId: student.id,
        assigned: assigned,
      ),
    );
    if (isClosed) return null;
    switch (result) {
      case Failure(:final failure):
        final latest = state;
        if (latest is CourseStudentsLoaded) {
          emit(
            latest.copyWith(
              busyStudentIds: {...latest.busyStudentIds}..remove(student.id),
              failure: failure,
            ),
          );
        }
        return failure;
      case Success():
        final latest = state;
        if (latest is CourseStudentsLoaded) {
          final enrolledStudentIds = {...latest.enrolledStudentIds};
          if (assigned) {
            enrolledStudentIds.add(student.id);
          } else {
            enrolledStudentIds.remove(student.id);
          }
          emit(
            latest.copyWith(
              enrolledStudentIds: enrolledStudentIds,
              busyStudentIds: {...latest.busyStudentIds}..remove(student.id),
              clearError: true,
            ),
          );
        }
        return null;
    }
  }
}
