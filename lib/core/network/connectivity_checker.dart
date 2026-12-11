import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_checker.g.dart';

/// Answers "is the device connected right now?". The mock API asks this
/// before every answer, so switching on airplane mode produces the real
/// error state, and Retry works again once the device reconnects.
abstract interface class ConnectivityChecker {
  Future<bool> isOnline();
}

class ConnectivityPlusChecker implements ConnectivityChecker {
  ConnectivityPlusChecker([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }
}

@Riverpod(keepAlive: true)
ConnectivityChecker connectivityChecker(Ref ref) => ConnectivityPlusChecker();
