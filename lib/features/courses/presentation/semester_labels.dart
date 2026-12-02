import 'package:uniconnect/core/l10n/l10n.dart';

final RegExp _semesterPattern = RegExp(r'^(\d{4})-(FALL|SPRING)$');

/// Translated names of the semesters stored as `<year>-FALL` and
/// `<year>-SPRING` (see `Semesters`).
extension SemesterLabels on AppLocalizations {
  /// `2026-FALL` is the fall semester of the academic year 2026/2027, and
  /// `2026-SPRING` the spring semester of 2025/2026. A value in another
  /// format is returned as is.
  String semesterLabel(String semester) {
    final match = _semesterPattern.firstMatch(semester);
    if (match == null) return semester;
    final year = int.parse(match.group(1)!);
    return match.group(2) == 'FALL'
        ? semesterFall('$year', '${year + 1}')
        : semesterSpring('${year - 1}', '$year');
  }
}
