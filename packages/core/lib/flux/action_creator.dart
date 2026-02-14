import 'package:core/flux/dispatcher.dart';
import 'package:core/flux/event_action.dart';

abstract class ActionCreator {
  ActionCreator();

  void dispatch(EventAction action) {
    Dispatcher().dispatch(action);
  }
}
