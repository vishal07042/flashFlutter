import 'package:shared_preferences/shared_preferences.dart';

enum FlashMode {
  flash,        // Default: Lines flash one by one
  peek,         // Show full code, user just reads
  fillInBlanks, // Hide key parts (conditions, variable names, operators)
  skeleton,     // Show only structure (loops, if statements) without logic
  fullRecall    // Completely blank canvas to reconstruct
}

class FlashSettings {
  static const String _flashSpeedKey = 'flash_speed';
  static const String _showTitleKey = 'show_title';
  static const String _flashModeKey = 'flash_mode';
  
  // Default values
  static const int defaultFlashSpeed = 900; // milliseconds
  static const bool defaultShowTitle = true;
  static const FlashMode defaultFlashMode = FlashMode.flash;

  static Future<int> getFlashSpeed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_flashSpeedKey) ?? defaultFlashSpeed;
  }

  static Future<void> setFlashSpeed(int speed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_flashSpeedKey, speed);
  }

  static Future<bool> getShowTitle() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_showTitleKey) ?? defaultShowTitle;
  }

  static Future<void> setShowTitle(bool show) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showTitleKey, show);
  }

  static Future<FlashMode> getFlashMode() async {
    final prefs = await SharedPreferences.getInstance();
    final modeString = prefs.getString(_flashModeKey);
    if (modeString == null) return defaultFlashMode;
    
    return FlashMode.values.firstWhere(
      (mode) => mode.toString() == modeString,
      orElse: () => defaultFlashMode,
    );
  }

  static Future<void> setFlashMode(FlashMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_flashModeKey, mode.toString());
  }

  // Helper to get mode display name
  static String getModeName(FlashMode mode) {
    switch (mode) {
      case FlashMode.flash:
        return 'Flash Mode';
      case FlashMode.peek:
        return 'Peek Mode';
      case FlashMode.fillInBlanks:
        return 'Fill-in-Blanks';
      case FlashMode.skeleton:
        return 'Skeleton Mode';
      case FlashMode.fullRecall:
        return 'Full Recall';
    }
  }

  // Helper to get mode description
  static String getModeDescription(FlashMode mode) {
    switch (mode) {
      case FlashMode.flash:
        return 'Lines flash one by one (default)';
      case FlashMode.peek:
        return 'Show full code, read at your pace';
      case FlashMode.fillInBlanks:
        return 'Hide key parts to test memory';
      case FlashMode.skeleton:
        return 'Show only structure, no logic';
      case FlashMode.fullRecall:
        return 'Blank canvas to reconstruct';
    }
  }
}
