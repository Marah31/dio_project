import 'package:shared_preferences/shared_preferences.dart';
import 'user_settings_repository.dart';

class UserSettingsRepositoryImpl implements UserSettingsRepository {
  final SharedPreferences _prefs;
  UserSettingsRepositoryImpl(this._prefs);
  
  static const _themeModeKey = 'theme_mode';
  static const _localeKey = 'locale';
  static const _onboardingSeenKey = 'onboarding_seen';
  static const _lastSessionKey = 'last_session';

  @override
  Future<void> setThemeMode(String theme) => _prefs.setString(_themeModeKey, theme);

  @override
  String getThemeMode() => _prefs.getString(_themeModeKey) ?? 'light';

  @override
  Future<void> setLocale(String languageCode) => _prefs.setString(_localeKey, languageCode);

  @override
  String getLocale() => _prefs.getString(_localeKey) ?? 'en';

  @override
  Future<void> setOnboardingSeen(bool seen) => _prefs.setBool(_onboardingSeenKey, seen);

  @override
  bool isOnboardingSeen() => _prefs.getBool(_onboardingSeenKey) ?? false;

  @override
  Future<void> setLastSession( DateTime timestamp) {
    return _prefs.setString(_lastSessionKey, timestamp.toIso8601String());
  }

  @override
  DateTime? getLastSession() {
    final raw = _prefs.getString(_lastSessionKey);
    return raw != null ? DateTime.tryParse(raw) : null;
  }
}