import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/courses/domain/usecases/get_professors.dart';
import 'package:uniconnect/features/courses/domain/usecases/set_course_professor.dart';
import 'package:uniconnect/features/profile/domain/entities/user_profile.dart';

part 'course_teachers_state.dart';

/// State and actions for assigning professors to a single course.
class CourseTeachersCubit extends Cubit<CourseTeachersState> {
  CourseTeachersCubit({
    required GetProfessors getProfessors,
    required SetCourseProfessor setCourseProfessor,
    required this.courseId,
  }) : _getProfessors = getProfessors,
       _setCourseProfessor = setCourseProfessor,
       super(const CourseTeachersLoading());

  final GetProfessors _getProfessors;
  final SetCourseProfessor _setCourseProfessor;
  final String courseId;

  Future<void> load(List<String> assignedProfessorIds) async {
    emit(const CourseTeachersLoading());
    final result = await _getProfessors(const NoParams());
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => CourseTeachersLoaded(
        professors: value,
        assignedProfessorIds: assignedProfessorIds.toSet(),
      ),
      Failure(:final failure) => CourseTeachersError(failure),
    });
  }

  Future<AppFailure?> setAssigned(UserProfile professor, bool assigned) async {
    final current = state;
    if (current is! CourseTeachersLoaded ||
        current.busyProfessorIds.contains(professor.id)) {
      return null;
    }
    emit(
      current.copyWith(
        busyProfessorIds: {...current.busyProfessorIds, professor.id},
        clearError: true,
      ),
    );

    final result = await _setCourseProfessor(
      SetCourseProfessorParams(
        courseId: courseId,
        professorId: professor.id,
        assigned: assigned,
      ),
    );
    if (isClosed) return null;
    switch (result) {
      case Failure(:final failure):
        final latest = state;
        if (latest is CourseTeachersLoaded) {
          emit(
            latest.copyWith(
              busyProfessorIds: {...latest.busyProfessorIds}
                ..remove(professor.id),
              failure: failure,
            ),
          );
        }
        return failure;
      case Success(:final value):
        final latest = state;
        if (latest is CourseTeachersLoaded) {
          emit(
            latest.copyWith(
              assignedProfessorIds: value.professorIds.toSet(),
              busyProfessorIds: {...latest.busyProfessorIds}
                ..remove(professor.id),
              clearError: true,
            ),
          );
        }
        return null;
    }
  }
}
