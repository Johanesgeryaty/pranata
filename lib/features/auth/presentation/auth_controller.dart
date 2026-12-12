import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../data/mock_auth_repository.dart';
import '../domain/auth_session.dart';

final authControllerProvider = ChangeNotifierProvider<AuthController>(
  (ref) => AuthController(),
);

typedef AuthNotifier = AuthController;

class AuthController extends ChangeNotifier {
  final MockAuthRepository _repository = MockAuthRepository();
  AuthSession? session;
  bool onboardingDone = false;
  bool ready = false;
  bool startupFailed = false;
  bool startupRetrying = false;
  bool _initializing = false;

  bool get isSignedIn => session != null;

  Future<void> initialize({bool notifyOnStart = true}) async {
    if (_initializing) return;
    _initializing = true;
    ready = false;
    startupFailed = false;
    startupRetrying = true;
    if (notifyOnStart) notifyListeners();
    try {
      onboardingDone = await _repository.onboardingDone.timeout(
        const Duration(seconds: 15),
      );
      session = await _repository.restore().timeout(
        const Duration(seconds: 15),
      );
    } catch (_) {
      startupFailed = true;
    } finally {
      ready = true;
      _initializing = false;
      startupRetrying = false;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() async {
    await _repository.completeOnboarding();
    onboardingDone = true;
    notifyListeners();
  }

  Future<void> signIn(String email, String password, bool remember) async {
    session = await _repository.signIn(email, password, remember);
    notifyListeners();
  }

  Future<void> signUp(String name, String email, String password) async {
    session = await _repository.signUp(name, email, password);
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    session = await _repository.signInWithGoogle();
    notifyListeners();
  }

  Future<void> changePassword(
    String email,
    String oldPassword,
    String newPassword,
  ) async {
    await _repository.changePassword(email, oldPassword, newPassword);
    session = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _repository.signOut();
    session = null;
    notifyListeners();
  }
}
