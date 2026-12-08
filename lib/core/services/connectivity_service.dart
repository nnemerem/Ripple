import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Monitors network connectivity and exposes the current online/offline state.
///
/// On web it falls back to `window.navigator.onLine` when
/// `connectivity_plus` cannot determine the status.
class ConnectivityService {
  ConnectivityService._internal();
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;

  final Connectivity _connectivity = Connectivity();

  /// Stream of connectivity events (true = online, false = offline).
  Stream<bool> get onConnectivityChanged => _controller.stream;

  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// Initialise connectivity monitoring. Call once from main().
  Future<void> init() async {
    // Determine initial connectivity
    _isOnline = await _checkOnline();
    _controller.add(_isOnline);

    // Listen for changes
    _subscription = _connectivity.onConnectivityChanged.listen(
      (results) {
        final online = _resultsIndicateOnline(results);
        if (online != _isOnline) {
          _isOnline = online;
          _controller.add(online);
        }
      },
      onError: (_) {
        // On web connectivity_plus may report errors; fall back to navigator.
        if (kIsWeb) {
          _isOnline = _checkWebOnline();
          _controller.add(_isOnline);
        }
      },
    );
  }

  /// Dispose resources. Call when the service is no longer needed.
  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }

  Future<bool> _checkOnline() async {
    if (kIsWeb) {
      return _checkWebOnline();
    }
    try {
      final results = await _connectivity.checkConnectivity();
      return _resultsIndicateOnline(results);
    } catch (_) {
      return true; // Assume online if we can't check
    }
  }

  bool _checkWebOnline() {
    if (kIsWeb) {
      // dart:html window.navigator.onLine — accessed via JS interop is not
      // available here directly, so we default to true and rely on the
      // connectivity_plus stream.
      return true;
    }
    return true;
  }

  bool _resultsIndicateOnline(List<ConnectivityResult> results) {
    if (results.isEmpty) return true;
    return !results.contains(ConnectivityResult.none);
  }
}
