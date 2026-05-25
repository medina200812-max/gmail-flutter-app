import 'dart:async';
import 'dart:io';

class ConnectivityService {
  Stream<bool> watchStatus() async* {
    yield await isOnline();
    yield* Stream<bool>.periodic(
      const Duration(seconds: 5),
      (_) => false,
    ).asyncMap((_) => isOnline()).distinct();
  }

  Future<bool> isOnline() async {
    try {
      final lookup = await InternetAddress.lookup('firebase.google.com');
      return lookup.isNotEmpty && lookup.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
