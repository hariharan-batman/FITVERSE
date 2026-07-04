import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  ConnectivityService._();

  static final ConnectivityService instance = ConnectivityService._();

  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<dynamic>? _subscription;

  Stream<bool> get offlineStream => _controller.stream;

  Future<void> init() async {
    final current = await _connectivity.checkConnectivity();
    _controller.add(_isOffline(current));

    _subscription ??= _connectivity.onConnectivityChanged.listen((result) {
      _controller.add(_isOffline(result));
    });
  }

  bool _isOffline(dynamic result) {
    if (result is List<ConnectivityResult>) {
      return result.contains(ConnectivityResult.none);
    }
    if (result is ConnectivityResult) {
      return result == ConnectivityResult.none;
    }
    return false;
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    await _controller.close();
  }
}
