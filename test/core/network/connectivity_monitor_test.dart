import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uniconnect/core/network/connectivity_monitor.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  late StreamController<List<ConnectivityResult>> changes;
  late MockConnectivity connectivity;

  setUp(() {
    changes = StreamController.broadcast();
    connectivity = MockConnectivity();
    when(
      () => connectivity.onConnectivityChanged,
    ).thenAnswer((_) => changes.stream);
  });

  tearDown(() => changes.close());

  /// How many times `onReconnected` emits for [events].
  Future<int> reconnectionsFor(List<List<ConnectivityResult>> events) async {
    final monitor = ConnectivityPlusMonitor(
      connectivity,
      settleDelay: Duration.zero,
    );
    var reconnections = 0;
    final subscription = monitor.onReconnected.listen((_) => reconnections++);
    events.forEach(changes.add);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await subscription.cancel();
    return reconnections;
  }

  test('emits when a network comes back', () async {
    expect(
      await reconnectionsFor([
        [ConnectivityResult.none],
        [ConnectivityResult.wifi],
      ]),
      1,
    );
  });

  test('does not emit when the network is lost', () async {
    expect(
      await reconnectionsFor([
        [ConnectivityResult.none],
      ]),
      0,
    );
  });

  test('emits when switching to another network', () async {
    expect(
      await reconnectionsFor([
        [ConnectivityResult.wifi],
        [ConnectivityResult.mobile],
      ]),
      2,
    );
  });

  test('waits for the network to settle before emitting', () async {
    final monitor = ConnectivityPlusMonitor(
      connectivity,
      settleDelay: const Duration(milliseconds: 100),
    );
    var emitted = false;
    final subscription = monitor.onReconnected.listen((_) => emitted = true);
    addTearDown(subscription.cancel);

    changes.add([ConnectivityResult.wifi]);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(emitted, isFalse);

    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(emitted, isTrue);
  });
}
