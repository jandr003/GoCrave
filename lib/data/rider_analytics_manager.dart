import 'package:flutter/material.dart';

class RiderAnalyticsManager extends ChangeNotifier {
  static final RiderAnalyticsManager _instance = RiderAnalyticsManager._internal();
  factory RiderAnalyticsManager() {
    return _instance;
  }
  RiderAnalyticsManager._internal();

  final List<double> _weeklyEarnings = [
    340.0,
    520.0,
    480.0,
    710.0,
    620.0,
    890.0,
    1250.0,
  ];

  List<double> get weeklyEarnings {
    return List.unmodifiable(_weeklyEarnings);
  }

  void addEarningsEntry(double amount) {
    if (_weeklyEarnings.isNotEmpty) {
      _weeklyEarnings[_weeklyEarnings.length - 1] += amount;
      notifyListeners();
    }
  }
}
