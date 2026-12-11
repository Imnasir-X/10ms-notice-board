import 'package:notice_board/core/network/connectivity_checker.dart';

class FakeConnectivity implements ConnectivityChecker {
  bool online = true;

  @override
  Future<bool> isOnline() async => online;
}
