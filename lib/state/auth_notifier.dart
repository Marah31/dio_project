import 'package:dio_project/state/app_settings_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'product_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthState {
  final AuthStatus status;
  final String? errorMessage;
  final User? user;

  const AuthState({required this.status, this.errorMessage, this.user});

  AuthState copyWith({AuthStatus? status, String? errorMessage, User? user}) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      user: user ?? this.user,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  SupabaseClient get _supabase => Supabase.instance.client;
  @override
  AuthState build() {
    return const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> checkAuthStatus() async {
    final session = _supabase.auth.currentSession;
    if (session != null && !session.isExpired) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: session.user,
      );
    } else {
      final tokenStorage = ref.read(tokenStorageProvider);
      final accessToken = await tokenStorage.getAccessToken();

      if (accessToken != null && accessToken.isNotEmpty) {
        state = state.copyWith(status: AuthStatus.authenticated);
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final repository = ref.read(authRepositoryProvider);
      await repository.login(email, password);
      ref.invalidate(productsProvider);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: _supabase.auth.currentUser,
      );
      final currentUser = _supabase.auth.currentUser;      
      if (currentUser != null) {
        await ref
            .read(appSettingsProvider.notifier)
            .onUserAuthenticated(currentUser.id);
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password.trim(),
        data: {'name': name.trim()},
      );

      final user = response.user;
      if (user != null) {
        await _saveUserToSupabase(user, customName: name);
      }

      state = state.copyWith(status: AuthStatus.authenticated, user: user);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<void> _saveUserToSupabase(User user, {String? customName}) async {
    final userData = {
      'id': user.id,
      'email': user.email ?? '',
      'name': customName ?? user.userMetadata?['name'] ?? '',
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabase.from('users').upsert(userData);
  }

  Future<void> logout() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      await _supabase.auth.signOut();
      final repository = ref.read(authRepositoryProvider);
      await repository.logout();
    } catch (_) {
    } finally {
      ref.invalidate(productsProvider);
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(() {
  return AuthController();
});
