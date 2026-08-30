import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class UserSettingsRepository {
  Future<void> setThemeMode(ThemeMode theme);
  ThemeMode getThemeMode();

  Future<void> setLocale(Locale languageCode);
  Locale getLocale();

  Future<void> setOnboardingSeen(bool seen);
  bool isOnboardingSeen();

  Future<void> setLastSession(DateTime timestamp);
  DateTime? getLastSession();
}
final userSettingsRepositoryProvider = Provider<UserSettingsRepository>((ref) {
  throw UnimplementedError(
    'Initialize userSettingsRepositoryProvider in main.dart',
  );
});