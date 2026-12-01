import 'package:flutter/material.dart';

class BlacklistedNumber {
  final String id;
  final String phoneNumber;
  final String reason;
  final String timestamp;

  BlacklistedNumber({
    required this.id,
    required this.phoneNumber,
    required this.reason,
    required this.timestamp,
  });
}

class AntiScamManager extends ChangeNotifier {
  static final AntiScamManager _instance = AntiScamManager._internal();
  factory AntiScamManager() {
    return _instance;
  }
  AntiScamManager._internal();

  bool _isCodOtpRequired = true;
  double _maxCodLimit = 1500.00;
  final List<BlacklistedNumber> _blacklist = [];

  bool get isCodOtpRequired {
    return _isCodOtpRequired;
  }

  double get maxCodLimit {
    return _maxCodLimit;
  }

  List<BlacklistedNumber> get blacklist {
    return List.unmodifiable(_blacklist);
  }

  void toggleCodOtp(bool required) {
    _isCodOtpRequired = required;
    notifyListeners();
  }

  void setMaxCodLimit(double limit) {
    _maxCodLimit = limit;
    notifyListeners();
  }

  void blacklistPhone(String phone, String reason) {
    _blacklist.insert(
      0,
      BlacklistedNumber(
        id: 'BLK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        phoneNumber: phone,
        reason: reason,
        timestamp: 'Just now',
      ),
    );
    notifyListeners();
  }

  void removeBlacklist(String id) {
    _blacklist.removeWhere((item) {
      return item.id == id;
    });
    notifyListeners();
  }

  bool isPhoneBlacklisted(String phone) {
    return _blacklist.any((item) {
      return item.phoneNumber == phone;
    });
  }
}
