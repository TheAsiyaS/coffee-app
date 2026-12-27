import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Whether the device has a network connection.
abstract interface class ConnectionMonitor {
  Stream<bool> get isOnline;
}

class DeviceConnectionMonitor implements ConnectionMonitor {
  @override
  Stream<bool> get isOnline async* {
    final connectivity = Connectivity();
    yield _isOnline(await connectivity.checkConnectivity());
    yield* connectivity.onConnectivityChanged.map(_isOnline);
  }

  static bool _isOnline(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}

final class ConnectivityStarted {
  const ConnectivityStarted();
}

/// The state is true while the device is online.
class ConnectivityBloc extends Bloc<ConnectivityStarted, bool> {
  ConnectivityBloc(ConnectionMonitor monitor) : super(true) {
    on<ConnectivityStarted>(
      (_, emit) => emit.forEach(
        monitor.isOnline,
        onData: (isOnline) => isOnline,
        // Without this information, screens still show their own errors.
        onError: (_, _) => true,
      ),
    );
  }
}
