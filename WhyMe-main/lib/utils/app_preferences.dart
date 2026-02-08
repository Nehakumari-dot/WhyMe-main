import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Settings
  static bool get soundEnabled => _prefs?.getBool('sound_enabled') ?? true;
  static set soundEnabled(bool value) => _prefs?.setBool('sound_enabled', value);

  static bool get vibrationEnabled => _prefs?.getBool('vibration_enabled') ?? true;
  static set vibrationEnabled(bool value) => _prefs?.setBool('vibration_enabled', value);

  static bool get notificationsEnabled => _prefs?.getBool('notifications_enabled') ?? false;
  static set notificationsEnabled(bool value) => _prefs?.setBool('notifications_enabled', value);

  // Analytics
  static int get totalRounds => _prefs?.getInt('total_rounds') ?? 0;
  static void incrementRounds() => _prefs?.setInt('total_rounds', totalRounds + 1);

  static int getModeUsage(String mode) => _prefs?.getInt('mode_$mode') ?? 0;
  static void incrementModeUsage(String mode) {
    final current = getModeUsage(mode);
    _prefs?.setInt('mode_$mode', current + 1);
  }

  // Game settings
  static int get maxWinners => _prefs?.getInt('max_winners') ?? 1;
  static set maxWinners(int value) => _prefs?.setInt('max_winners', value);
}