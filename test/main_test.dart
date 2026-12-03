import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/main.dart' as app;

void main() {
  testWidgets('shows a notice instead of initializing Firebase on Linux', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    try {
      await app.main();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
    await tester.pump();

    expect(
      find.text(
        'Firebase is not supported on Linux desktop. '
        'Run UniConnect on Android or iOS.',
      ),
      findsOneWidget,
    );
  });
}
