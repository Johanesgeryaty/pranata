import 'package:shared_preferences/shared_preferences.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

class MockAuthRepository implements AuthRepository {
  static const _doneKey = 'onboarding_done';
  static const _emailKey = 'mock_session_email';
  static const _nameKey = 'mock_session_name';
  static const _rememberKey = 'mock_session_remember';

  @override
  Stream<AuthSession?> get authStateChanges =>
      const Stream<AuthSession?>.empty();

  @override
  Future<bool> get onboardingDone async =>
      (await SharedPreferences.getInstance()).getBool(_doneKey) ?? false;

  @override
  Future<AuthSession?> restore() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_rememberKey) ?? false)) return null;
    final email = prefs.getString(_emailKey);
    if (email == null) return null;
    return AuthSession(
      name: prefs.getString(_nameKey) ?? 'Warga',
      email: email,
    );
  }

  @override
  Future<void> completeOnboarding() async {
    await (await SharedPreferences.getInstance()).setBool(_doneKey, true);
  }

  @override
  Future<AuthSession> signIn(
    String email,
    String password,
    bool remember,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final session = AuthSession(
      name: _nameFromEmail(email),
      email: email.trim(),
    );
    await _save(session, remember);
    return session;
  }

  @override
  Future<AuthSession> signUp(String name, String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final session = AuthSession(name: name.trim(), email: email.trim());
    await _save(session, true);
    return session;
  }

  @override
  Future<AuthSession> signInWithGoogle() async {
    final session = AuthSession(
      name: 'Warga Pranata',
      email: 'warga@example.com',
    );
    await _save(session, true);
    return session;
  }

  @override
  Future<void> changePassword(
    String email,
    String oldPassword,
    String newPassword,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await signOut();
  }

  @override
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_rememberKey);
  }

  Future<void> _save(AuthSession session, bool remember) async {
    final prefs = await SharedPreferences.getInstance();
    if (!remember) {
      await prefs.remove(_emailKey);
      await prefs.remove(_nameKey);
      await prefs.remove(_rememberKey);
      return;
    }
    await prefs.setString(_emailKey, session.email);
    await prefs.setString(_nameKey, session.name);
    await prefs.setBool(_rememberKey, true);
  }

  String _nameFromEmail(String email) =>
      email.split('@').first.trim().replaceAll(RegExp(r'[._-]'), ' ');
}
