import 'package:flutter/services.dart';
import 'app_preferences.dart';

class VibrationUtils {
  static Future<void> light() async {
    if (AppPreferences.vibrationEnabled) {
      try {
        await HapticFeedback.lightImpact();
      } catch (e) {
        // Vibration not supported on this device
      }
    }
  }

  static Future<void> medium() async {
    if (AppPreferences.vibrationEnabled) {
      try {
        await HapticFeedback.mediumImpact();
      } catch (e) {
        // Vibration not supported on this device
      }
    }
  }

  static Future<void> heavy() async {
    if (AppPreferences.vibrationEnabled) {
      try {
        await HapticFeedback.heavyImpact();
      } catch (e) {
        // Vibration not supported on this device
      }
    }
  }

  static Future<void> selection() async {
    if (AppPreferences.vibrationEnabled) {
      try {
        await HapticFeedback.selectionClick();
      } catch (e) {
        // Vibration not supported on this device
      }
    }
  }
}