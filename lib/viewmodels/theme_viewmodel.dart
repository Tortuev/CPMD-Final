import 'package:flutter/foundation.dart';

import '../core/services/local_cache_service.dart';

class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel(this._cacheService);

  final LocalCacheService _cacheService;

  bool _isDark = false;
  bool _notificationsEnabled = true;
  String _language = 'English';

  bool get isDark => _isDark;
  bool get notificationsEnabled => _notificationsEnabled;
  String get language => _language;

  void load() {
    _isDark = _cacheService.getBool('dark_mode');
    _notificationsEnabled = _cacheService.getBool(
      'notifications_enabled',
      fallback: true,
    );
    _language = _cacheService.getString('language', fallback: 'English');
  }

  Future<void> setDarkMode(bool value) async {
    _isDark = value;
    await _cacheService.setBool('dark_mode', value);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _cacheService.setBool('notifications_enabled', value);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    _language = value;
    await _cacheService.setString('language', value);
    notifyListeners();
  }
}
