import 'package:flutter/material.dart';

class SupportManager extends ChangeNotifier {
  static final SupportManager _instance = SupportManager._internal();
  factory SupportManager() {
    return _instance;
  }
  SupportManager._internal();

  final List<Map<String, dynamic>> _threads = [];

  List<Map<String, dynamic>> get threads {
    return List.unmodifiable(_threads);
  }

  void addThread(Map<String, dynamic> thread) {
    _threads.insert(0, thread);
    notifyListeners();
  }
}
