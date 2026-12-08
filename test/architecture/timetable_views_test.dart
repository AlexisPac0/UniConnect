import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the dependency inversion of the timetable views (see "Timetable
/// views" in docs/architecture.md): the app knows only the
/// `timetable_view_core` interface, and each view package knows only that
/// interface.
void main() {
  const core = 'timetable_view_core';
  const compositionRoot = 'lib/core/di/injection.dart';

  final packages = Directory('packages')
      .listSync()
      .whereType<Directory>()
      .map((dir) => dir.uri.pathSegments.lastWhere((s) => s.isNotEmpty))
      .toList();
  final viewPackages = packages.where((name) => name != core).toList();

  List<File> dartFiles(String path) {
    final dir = Directory(path);
    if (!dir.existsSync()) return [];
    return dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .toList();
  }

  List<String> imports(File file) {
    return file
        .readAsLinesSync()
        .map((line) => line.trim())
        .where(
          (line) => line.startsWith('import ') || line.startsWith('export '),
        )
        .toList();
  }

  test('the core package exists', () {
    expect(packages, contains(core));
  });

  test('view packages never depend on the app, Firebase or another view', () {
    final violations = <String>[];
    for (final package in packages) {
      final allowed = {package, core};
      for (final file in dartFiles('packages/$package/lib')) {
        for (final directive in imports(file)) {
          final match = RegExp(r'package:(\w+)/').firstMatch(directive);
          final imported = match?.group(1);
          if (imported == null) continue;
          final isLocal = packages.contains(imported);
          final isForbidden = const [
            'uniconnect',
            'firebase_core',
            'firebase_auth',
            'cloud_firestore',
            'get_it',
            'flutter_bloc',
            'go_router',
          ].contains(imported);
          if (isForbidden || (isLocal && !allowed.contains(imported))) {
            violations.add('${file.path}: $directive');
          }
        }
      }
    }
    expect(violations, isEmpty);
  });

  test('only the composition root imports a view implementation', () {
    final violations = <String>[];
    for (final file in dartFiles('lib')) {
      if (file.path == compositionRoot) continue;
      for (final directive in imports(file)) {
        if (viewPackages.any((name) => directive.contains('package:$name/'))) {
          violations.add('${file.path}: $directive');
        }
      }
    }
    expect(violations, isEmpty);
  });
}
