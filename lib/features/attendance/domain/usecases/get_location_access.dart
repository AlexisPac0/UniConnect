import 'package:equatable/equatable.dart';
import 'package:uniconnect/core/result/result.dart';
import 'package:uniconnect/core/usecase/usecase.dart';
import 'package:uniconnect/features/attendance/domain/repositories/location_repository.dart';

class GetLocationAccessParams extends Equatable {
  const GetLocationAccessParams({required this.request});

  /// Whether the system may ask the student for the permission. Only after
  /// the app has explained why it is needed.
  final bool request;

  @override
  List<Object?> get props => [request];
}

/// Tells whether the precise location can be read (SCRUM-40).
class GetLocationAccess extends UseCase<void, GetLocationAccessParams> {
  const GetLocationAccess(this._repository);

  final LocationRepository _repository;

  @override
  Future<Result<void>> call(GetLocationAccessParams params) {
    return params.request
        ? _repository.requestAccess()
        : _repository.checkAccess();
  }
}
