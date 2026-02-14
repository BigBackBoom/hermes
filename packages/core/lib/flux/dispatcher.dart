import 'dart:async';

import 'package:core/flux/event_action.dart';
import 'package:core/flux/event_store.dart';

class Dispatcher {
  static final Dispatcher _instance = Dispatcher._internal();

  Dispatcher._internal();

  factory Dispatcher() => _instance;

  final StreamController<EventAction> _controller =
      StreamController.broadcast();

  final Map<Object, StreamSubscription?> _subscriptions = {};

  void dispatch(EventAction action) {
    _controller.add(action);
  }

  void subscribe(EventStore store) {
    if (_subscriptions[store] != null) throw StateError('already exists');
    _subscriptions[store] = _controller.stream.listen(store.onAction);
  }

  void unsubscribe(EventStore store) {
    final subscription = _subscriptions[store];
    if (subscription != null) {
      subscription.cancel();
      _subscriptions[store] = null;
    }

    if (_subscriptions.values.where((e) => e != null).isEmpty) {
      _controller.close();
    }
  }
}
