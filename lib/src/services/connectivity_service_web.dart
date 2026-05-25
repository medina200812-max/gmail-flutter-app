import 'dart:async';

class ConnectivityService {
  Stream<bool> watchStatus() => Stream<bool>.value(true);

  Future<bool> isOnline() async => true;
}
