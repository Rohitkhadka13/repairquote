import 'dart:async';

/// Broadcasts session-expiry events from the network layer to the auth bloc.
///
/// The refresh interceptor cannot depend on the bloc, so it publishes here and
/// the bloc translates the event into state.
class AuthSessionEvents {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get expired => _controller.stream;

  void notifyExpired() {
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  Future<void> dispose() => _controller.close();
}
