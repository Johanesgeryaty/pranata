import 'auth_session.dart';

abstract interface class AuthRepository {
  Future<bool> get onboardingDone;
  Stream<AuthSession?> get authStateChanges;
  Future<AuthSession?> restore();
  Future<void> completeOnboarding();
  Future<AuthSession?> signIn(String email, String password, bool remember);
  Future<AuthSession?> signUp(String name, String email, String password);
  Future<AuthSession?> signInWithGoogle();
  Future<void> changePassword(
    String email,
    String oldPassword,
    String newPassword,
  );
  Future<void> signOut();
}
