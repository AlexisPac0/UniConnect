import 'package:connectivity_plus/connectivity_plus.dart';

/// Tells when the device gets a network, so that a screen showing offline
/// data can refresh itself.
abstract interface class ConnectivityMonitor {
  /// Emits each time a network becomes available: after a period without
  /// one, or when the device switches to another one. May also emit once
  /// when listened to while connected.
  Stream<void> get onReconnected;
}

/// [ConnectivityMonitor] backed by connectivity_plus.
class ConnectivityPlusMonitor implements ConnectivityMonitor {
  const ConnectivityPlusMonitor(
    this._connectivity, {
    this.settleDelay = const Duration(seconds: 2),
  });

  final Connectivity _connectivity;

  /// Time left to the new network before it is used.
  ///
  /// The platform reports a network as soon as its interface is up. At that
  /// moment Firestore may still consider itself offline and reject a server
  /// read at once, and nothing would trigger another one.
  final Duration settleDelay;

  @override
  Stream<void> get onReconnected {
    return _connectivity.onConnectivityChanged
        .where((results) => !results.contains(ConnectivityResult.none))
        .asyncMap((_) => Future<void>.delayed(settleDelay));
  }
}
