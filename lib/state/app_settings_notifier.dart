import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio_project/repository/user_settings_repository.dart';
import 'package:dio_project/state/app_settings_state.dart';

final userSettingsRepositoryProvider = Provider<UserSettingsRepository>((ref) {
  throw UnimplementedError('Initialize userSettingsRepositoryProvider in main.dart');
});

class ThemeModeNotifier extends Notifier<ThemeMode> {
  late final UserSettingsRepository _repo;

  @override
  ThemeMode build() {
    _repo = ref.watch(userSettingsRepositoryProvider);
    final savedTheme = _repo.getThemeMode();
    return savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    final nextMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    state = nextMode;
    await _repo.setThemeMode(nextMode == ThemeMode.dark ? 'dark' : 'light');
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  late final UserSettingsRepository _repo;

  @override
  Locale build() {
    _repo = ref.watch(userSettingsRepositoryProvider);
    return Locale(_repo.getLocale());
  }

  Future<void> toggleLanguage() async {
    final nextLocale = state.languageCode == 'en' ? const Locale('ar') : const Locale('en');
    state = nextLocale;
    await _repo.setLocale(nextLocale.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);


class AppSettingsNotifier extends Notifier<AppSettingsState> {
  late final UserSettingsRepository _repo;

  @override
  AppSettingsState build() {
    _repo = ref.watch(userSettingsRepositoryProvider);

    final storedLastSession = _repo.getLastSession();

    _repo.setLastSession(DateTime.now());

    return AppSettingsState(
      hasSeenOnboarding: _repo.isOnboardingSeen(),
      lastSession: storedLastSession,
    );
  }

  Future<void> completeOnboarding() async {
    await _repo.setOnboardingSeen(true);
    state = state.copyWith(hasSeenOnboarding: true);
  }

  Future<void> onUserAuthenticated(String userId) async {
    final previousSession = _repo.getLastSession();
    final now = DateTime.now();
    await _repo.setLastSession(now);
    state = state.copyWith(lastSession: previousSession);
  }
}
final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettingsState>(
  AppSettingsNotifier.new,
);