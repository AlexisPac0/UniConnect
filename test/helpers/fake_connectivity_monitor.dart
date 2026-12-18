import 'dart:async';

import 'package:uniconnect/core/network/connectivity_monitor.dart';

/// [ConnectivityMonitor] driven by the test, standing for the device.
class FakeConnectivityMonitor implements ConnectivityMonitor {
  final StreamController<void> _reconnections =
      StreamController<void>.broadcast();

  @override
  Stream<void> get onReconnected => _reconnections.stream;

  bool get hasListener => _reconnections.hasListener;

  /// Simulates the network coming back.
  void reconnect() => _reconnections.add(null);
}
