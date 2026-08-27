abstract class UserSettingsRepository {
  Future<void> setThemeMode(String theme);
  String getThemeMode();

  Future<void> setLocale(String languageCode);
  String getLocale();

  Future<void> setOnboardingSeen(bool seen);
  bool isOnboardingSeen();

  Future<void> setLastSession(DateTime timestamp);
  DateTime? getLastSession();
}