import 'package:material_ui/material_ui.dart';

enum ViewState { idle, busy }

class BaseProvider extends ChangeNotifier {
  ViewState _state = ViewState.idle;

  ViewState get state => _state;

  bool get isBusy => _state == ViewState.busy;

  void setBusy() {
    _state = ViewState.busy;
    notifyListeners();
  }

  void setIdle() {
    _state = ViewState.idle;
    notifyListeners();
  }
}
