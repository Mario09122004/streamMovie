import 'package:flutter/material.dart';

class NavigationController extends ChangeNotifier {
  int _currentTabIndex = 0;
  final FocusNode searchFocusNode = FocusNode();

  int get currentTabIndex => _currentTabIndex;

  void selectTab(int index, {bool focusSearch = false}) {
    if (_currentTabIndex != index) {
      _currentTabIndex = index;
      notifyListeners();
    }
    if (focusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (searchFocusNode.canRequestFocus) {
          searchFocusNode.requestFocus();
        }
      });
    }
  }

  void reset() {
    _currentTabIndex = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    searchFocusNode.dispose();
    super.dispose();
  }
}

