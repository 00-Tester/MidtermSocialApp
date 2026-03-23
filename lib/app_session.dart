// Session: offline mode preference (persisted) so the user must choose login vs offline.
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSession extends ChangeNotifier {
  static const _keyOffline = 'offline_mode';

  bool _loaded = false;
  bool _offlineMode = false;

  bool get loaded => _loaded;
  bool get offlineMode => _offlineMode;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _offlineMode = prefs.getBool(_keyOffline) ?? false;
    _loaded = true;
    notifyListeners();
  }

  Future<void> setOfflineMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value) {
      await prefs.setBool(_keyOffline, true);
    } else {
      await prefs.remove(_keyOffline);
    }
    _offlineMode = value;
    notifyListeners();
  }
}
