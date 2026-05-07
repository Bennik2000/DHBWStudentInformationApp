import 'package:mutex/mutex.dart';
import 'cancellation_token.dart';

class CancelableMutex {
  final Mutex _mutex = Mutex();
  CancellationToken? _token;
  CancellationToken get token => _token ?? CancellationToken();

  void cancel() {
    _token?.cancel();
  }

  Future acquireAndCancelOther() async {
    if (!(_token?.isCancelled() ?? false)) {
      _token?.cancel();
    }

    await _mutex.acquire();

    _token = CancellationToken();
  }

  void release() {
    _mutex.release();
    _token = null;
  }
}
