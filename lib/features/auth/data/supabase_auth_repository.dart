import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  static const String _onboardingKey = 'onboarding_done';
  static const String _rememberKey = 'supabase_session_remembered';
  static const String redirectUrl = 'id.ac.bsi.pranata://login-callback';

  final SupabaseClient _client;

  @override
  Stream<AuthSession?> get authStateChanges => _client.auth.onAuthStateChange
      .map((event) => _fromUser(event.session?.user));

  @override
  Future<bool> get onboardingDone async =>
      (await SharedPreferences.getInstance()).getBool(_onboardingKey) ?? false;

  @override
  Future<AuthSession?> restore() async {
    final preferences = await SharedPreferences.getInstance();
    if (!(preferences.getBool(_rememberKey) ?? true)) {
      await _client.auth.signOut(scope: SignOutScope.local);
      return null;
    }
    return _fromUser(_client.auth.currentUser);
  }

  @override
  Future<void> completeOnboarding() async {
    await (await SharedPreferences.getInstance()).setBool(_onboardingKey, true);
  }

  @override
  Future<AuthSession?> signIn(
    String email,
    String password,
    bool remember,
  ) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      await _saveRememberChoice(remember);
      return _fromUser(response.user);
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<AuthSession?> signUp(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: <String, dynamic>{'full_name': name.trim()},
      );
      await _saveRememberChoice(true);
      final user = response.user;
      if (response.session == null || user == null) {
        throw const AppFailure(AppFailureType.emailConfirmationRequired);
      }
      return _fromUser(user);
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<AuthSession?> signInWithGoogle() async {
    try {
      await _saveRememberChoice(true);
      final launched = await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectUrl,
      );
      if (!launched) {
        throw const AppFailure(AppFailureType.providerUnavailable);
      }
      // OAuth completes asynchronously through authStateChanges after the
      // browser returns to the app via the registered deep link.
      return null;
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<void> changePassword(
    String email,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: oldPassword,
      );
      await _client.auth.updateUser(UserAttributes(password: newPassword));
      await _client.auth.signOut(scope: SignOutScope.local);
      await _saveRememberChoice(false);
    } catch (error) {
      if (_client.auth.currentSession != null) {
        await _client.auth.signOut(scope: SignOutScope.local);
      }
      throw _mapFailure(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
      await _saveRememberChoice(false);
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  Future<void> _saveRememberChoice(bool remember) async {
    await (await SharedPreferences.getInstance()).setBool(
      _rememberKey,
      remember,
    );
  }

  AuthSession? _fromUser(User? user) {
    if (user == null) return null;
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final name =
        metadata['full_name'] ??
        metadata['name'] ??
        user.email?.split('@').first ??
        'Warga';
    final email = user.email;
    if (email == null || email.isEmpty) return null;
    return AuthSession(name: name.toString(), email: email);
  }

  AppFailure _mapFailure(Object error) {
    if (error is AppFailure) return error;
    if (error is TimeoutException) {
      return const AppFailure(AppFailureType.timeout);
    }
    if (error is AuthRetryableFetchException) {
      return const AppFailure(AppFailureType.network);
    }
    if (error is AuthWeakPasswordException) {
      return const AppFailure(AppFailureType.weakPassword);
    }
    if (error is AuthException) {
      final code = error.code?.toLowerCase();
      if (error.statusCode != null &&
          int.tryParse(error.statusCode!) != null &&
          int.parse(error.statusCode!) >= 500) {
        return const AppFailure(AppFailureType.server);
      }
      if (code == 'invalid_credentials' || code == 'invalid_grant') {
        return const AppFailure(AppFailureType.invalidCredentials);
      }
      if (code == 'email_exists' || code == 'user_already_exists') {
        return const AppFailure(AppFailureType.emailAlreadyRegistered);
      }
      if (code == 'weak_password') {
        return const AppFailure(AppFailureType.weakPassword);
      }
      if (code == 'provider_disabled') {
        return const AppFailure(AppFailureType.providerUnavailable);
      }
      if (code?.contains('rate_limit') ?? false) {
        return const AppFailure(AppFailureType.server);
      }
    }
    return const AppFailure(AppFailureType.unknown);
  }
}
