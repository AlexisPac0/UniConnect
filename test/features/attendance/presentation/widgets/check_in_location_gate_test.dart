import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/error/failure.dart';
import 'package:uniconnect/core/widgets/widgets.dart';
import 'package:uniconnect/features/attendance/domain/entities/geo_location.dart';
import 'package:uniconnect/features/attendance/domain/failures/check_in_location_failures.dart';
import 'package:uniconnect/features/attendance/domain/usecases/open_location_settings.dart';
import 'package:uniconnect/features/attendance/presentation/check_in_location_messages.dart';
import 'package:uniconnect/features/attendance/presentation/cubit/check_in_location_cubit.dart';
import 'package:uniconnect/features/attendance/presentation/widgets/check_in_location_gate.dart';
import 'package:uniconnect/l10n/app_localizations_hr.dart';

import '../../../../helpers/pump_themed.dart';

class MockCheckInLocationCubit extends MockCubit<CheckInLocationState>
    implements CheckInLocationCubit {}

void main() {
  late MockCheckInLocationCubit cubit;

  setUpAll(() => registerFallbackValue(LocationSettingsTarget.app));

  setUp(() {
    cubit = MockCheckInLocationCubit();
    when(cubit.requestPermission).thenAnswer((_) async {});
    when(cubit.retry).thenAnswer((_) async {});
    when(() => cubit.openSettings(any())).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, CheckInLocationState state) async {
    when(() => cubit.state).thenReturn(state);
    await pumpThemed(
      tester,
      BlocProvider<CheckInLocationCubit>.value(
        value: cubit,
        child: CheckInLocationView(
          builder: (_, location) => Text('scanner at ${location.latitude}'),
        ),
      ),
    );
  }

  testWidgets('shows a loader while checking', (tester) async {
    await pumpView(tester, const CheckInLocationChecking());

    expect(find.byType(AppLoader), findsOneWidget);
  });

  testWidgets('explains why the location is needed, then asks for it', (
    tester,
  ) async {
    await pumpView(tester, const CheckInLocationExplanation());

    expect(find.text('Your location is needed'), findsOneWidget);
    expect(find.textContaining('never in the background'), findsOneWidget);
    verifyNever(cubit.requestPermission);

    await tester.tap(find.text('Continue'));

    verify(cubit.requestPermission).called(1);
  });

  testWidgets('shows the check-in screen once verified', (tester) async {
    await pumpView(
      tester,
      const CheckInLocationVerified(GeoLocation(latitude: 46, longitude: 16)),
    );

    expect(find.text('scanner at 46.0'), findsOneWidget);
  });

  testWidgets('a refusal outside gives the distance and the radius', (
    tester,
  ) async {
    await pumpView(
      tester,
      const CheckInLocationRefused(
        OutsideFacultyAreaFailure(distanceMeters: 555.9, radiusMeters: 250),
      ),
    );

    expect(
      find.text(
        'You are outside the faculty area: about 556 m from its center, and '
        'the allowed radius is 250 m. Your attendance was not recorded.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('scanner'), findsNothing);

    await tester.tap(find.text('Retry'));

    verify(cubit.retry).called(1);
  });

  final cases = <AppFailure, (String, String?, LocationSettingsTarget?)>{
    const LocationPermissionDeniedFailure(): (
      'Without your location',
      null,
      null,
    ),
    const LocationPermissionBlockedFailure(): (
      'is blocked',
      'Open app settings',
      LocationSettingsTarget.app,
    ),
    const ApproximateLocationFailure(): (
      'approximate location is not enough',
      'Open app settings',
      LocationSettingsTarget.app,
    ),
    const LocationDisabledFailure(): (
      'turned off',
      'Turn on location',
      LocationSettingsTarget.device,
    ),
    const LocationUnavailableFailure(): ('could not be found', null, null),
    const InaccurateLocationFailure(accuracyMeters: 1800, radiusMeters: 250): (
      'about 1.8 km, more than the allowed radius of 250 m',
      null,
      null,
    ),
    const InaccurateLocationFailure(radiusMeters: 250): (
      'accuracy of your position is unknown',
      null,
      null,
    ),
  };
  cases.forEach((failure, expected) {
    final (message, settingsLabel, target) = expected;
    testWidgets('explains "$message"', (tester) async {
      await pumpView(tester, CheckInLocationRefused(failure));

      expect(find.textContaining(message), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(
        find.byType(AppButton),
        findsNWidgets(settingsLabel == null ? 1 : 2),
      );
      if (settingsLabel != null) {
        await tester.tap(find.text(settingsLabel));
        verify(() => cubit.openSettings(target!)).called(1);
      }
    });
  });

  test('a distance just over the radius never reads as the radius', () {
    final message = AppLocalizationsHr().checkInLocationMessage(
      const OutsideFacultyAreaFailure(distanceMeters: 250.2, radiusMeters: 250),
    );

    expect(message, contains('251 m'));
    expect(message, contains('250 m'));
  });

  test('distances use the decimal separator of the language', () {
    expect(
      AppLocalizationsHr().checkInLocationMessage(
        const OutsideFacultyAreaFailure(
          distanceMeters: 1234,
          radiusMeters: 250,
        ),
      ),
      contains('1,2 km'),
    );
  });
}
