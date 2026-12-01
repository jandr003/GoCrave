import 'package:flutter/material.dart';

class MerchantAutoAcceptManager extends ChangeNotifier {
  static final MerchantAutoAcceptManager _instance = MerchantAutoAcceptManager._internal();
  factory MerchantAutoAcceptManager() {
    return _instance;
  }
  MerchantAutoAcceptManager._internal();

  bool _isAutoAcceptEnabled = false;
  int _estimatedPrepMinutes = 15;

  bool get isAutoAcceptEnabled {
    return _isAutoAcceptEnabled;
  }

  int get estimatedPrepMinutes {
    return _estimatedPrepMinutes;
  }

  void toggleAutoAccept(bool enabled) {
    _isAutoAcceptEnabled = enabled;
    notifyListeners();
  }

  void setPrepMinutes(int mins) {
    _estimatedPrepMinutes = mins;
    notifyListeners();
  }
}
