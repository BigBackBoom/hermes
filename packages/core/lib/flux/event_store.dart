import 'package:core/flux/dispatcher.dart';
import 'package:core/flux/event_action.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

typedef InitProcedure = Function();

abstract class EventStore<T> extends Notifier<T> {
  bool _isDisposed = false;
  final T _initialState;
  final Function? _initProcedure;

  EventStore(this._initialState, {Function? initProcedure})
    : _initProcedure = initProcedure;

  @override
  T build() {
    Dispatcher().subscribe(this);
    if (_initProcedure != null) {
      _initProcedure();
    }

    // Clean up when the provider is disposed
    ref.onDispose(() {
      _isDisposed = true;
      Dispatcher().unsubscribe(this);
    });

    return _initialState;
  }

  void onAction(EventAction action);

  void updateState(T newState) {
    if (!_isDisposed) {
      state = newState;
    }
  }
}
