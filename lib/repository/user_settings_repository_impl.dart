import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_settings_repository.dart';
import 'package:flutter/widgets.dart';

class UserSettingsRepositoryImpl implements UserSettingsRepository {
  final SharedPreferences _prefs;
  UserSettingsRepositoryImpl._(this._prefs);

  static const _themeModeKey = 'theme_mode';
  static const _localeKey = 'locale';
  static const _onboardingSeenKey = 'onboarding_seen';
  static const _lastSessionKey = 'last_session';
  static const List<Locale> supportedLocales = [Locale('en'), Locale('ar')];
  Locale deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;

  static Future<UserSettingsRepositoryImpl> init() async {
    final prefs = await SharedPreferences.getInstance();
    return UserSettingsRepositoryImpl._(prefs);
  }

  @override
  Future<void> setThemeMode(ThemeMode theme) =>
      _prefs.setString(_themeModeKey, theme.name);

  @override
  ThemeMode getThemeMode() {
    final raw = _prefs.getString(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => ThemeMode.light,
    );
  }

  @override
  Future<void> setLocale(Locale languageCode) =>
      _prefs.setString(_localeKey, languageCode.languageCode);

  @override
  Locale getLocale() {
    final raw = _prefs.getString(_localeKey);
    if (raw == null || raw.isEmpty) {
      return deviceLocale;
    }

    return supportedLocales.firstWhere(
      (supported) => supported.languageCode == raw,
      orElse: () => deviceLocale,
    );
  }

  @override
  Future<void> setOnboardingSeen(bool seen) =>
      _prefs.setBool(_onboardingSeenKey, seen);

  @override
  bool isOnboardingSeen() => _prefs.getBool(_onboardingSeenKey) ?? false;

  @override
  Future<void> setLastSession(DateTime timestamp) {
    return _prefs.setString(_lastSessionKey, timestamp.toIso8601String());
  }

  @override
  DateTime? getLastSession() {
    final raw = _prefs.getString(_lastSessionKey);
    return raw != null ? DateTime.tryParse(raw) : null;
  }
}
