import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio_project/repository/user_settings_repository.dart';
import 'package:dio_project/state/app_settings_state.dart';

final userSettingsRepositoryProvider = Provider<UserSettingsRepository>((ref) {
  throw UnimplementedError(
    'Initialize userSettingsRepositoryProvider in main.dart',
  );
});

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final repo = ref.watch(userSettingsRepositoryProvider);
    return repo.getThemeMode();
  }

  Future<void> toggleTheme() async {
    final repo = ref.read(userSettingsRepositoryProvider);
    final nextMode = switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    state = nextMode;
    await repo.setThemeMode(nextMode);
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
    return _repo.getLocale();
  }

  Future<void> toggleLanguage() async {
    final nextLocale = state.languageCode == 'en'
        ? const Locale('ar')
        : const Locale('en');
    state = nextLocale;
    await _repo.setLocale(nextLocale);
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
    return AppSettingsState(
      hasSeenOnboarding: _repo.isOnboardingSeen(),
      lastSession: storedLastSession,
    );
  }

  Future<void> completeOnboarding() async {
    await _repo.setOnboardingSeen(true);
    state = state.copyWith(hasSeenOnboarding: true);
  }

  Future<void> onUserAuthenticated() async {
    final previousSession = _repo.getLastSession();
    final now = DateTime.now();
    await _repo.setLastSession(now);
    state = state.copyWith(lastSession: previousSession);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettingsState>(
      AppSettingsNotifier.new,
    );
