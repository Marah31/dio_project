class AppSettingsState {
  final bool hasSeenOnboarding;
  final DateTime? lastSession;

  const AppSettingsState({
    required this.hasSeenOnboarding,
    this.lastSession,
  });

  AppSettingsState copyWith({
    bool? hasSeenOnboarding,
    DateTime? lastSession,
  }) {
    return AppSettingsState(
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      lastSession: lastSession ?? this.lastSession,
    );
  }
}