import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/colors.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController pageController = PageController();
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final titles = [
      s.onboardingWelcomeTitle,
      s.onboardingHelpTitle,
      s.onboardingLawTitle,
    ];
    final bodies = [
      s.onboardingWelcomeBody,
      s.onboardingHelpBody,
      s.onboardingLawBody,
    ];
    final images = [
      null,
      'assets/images/onboarding/onboarding-2.png',
      'assets/images/onboarding/onboarding-3.png',
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: page == 0
                  ? null
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => pageController.previousPage(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                        ),
                        icon: const Icon(Icons.arrow_back),
                      ),
                    ),
            ),
            Expanded(
              child: PageView.builder(
                controller: pageController,
                itemCount: 3,
                onPageChanged: (v) {
                  setState(() => page = v);
                  if (v == 2) {
                    ref.read(authControllerProvider).completeOnboarding();
                  }
                },
                itemBuilder: (_, i) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (images[i] == null)
                      Image.asset(
                        'assets/images/brand/logo-pranata.png',
                        height: 205,
                        fit: BoxFit.contain,
                      )
                    else
                      Image.asset(images[i]!, height: 320, fit: BoxFit.contain),
                    const SizedBox(height: 26),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        titles[i],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: PranataColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        bodies[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: Colors.blueGrey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PageDots(activePage: page),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
              child: page < 2
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () async {
                            await ref
                                .read(authControllerProvider)
                                .completeOnboarding();
                            if (context.mounted) context.go('/login');
                          },
                          child: Text(s.skip),
                        ),
                        TextButton(
                          onPressed: () => pageController.nextPage(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          ),
                          child: Text(
                            s.next,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        AuthActionButton(
                          label: s.createAccount,
                          onPressed: () => context.go('/register'),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(s.alreadyAccount),
                            TextButton(
                              onPressed: () => context.go('/login'),
                              child: Text(s.loginLink),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final email = TextEditingController(), password = TextEditingController();
  bool remember = true, busy = false, obscure = true;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return AuthPage(
      title: s.loginTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthField(
            label: s.email,
            hint: s.enterEmail,
            controller: email,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          AuthField(
            label: s.password,
            hint: s.enterPassword,
            controller: password,
            icon: Icons.lock_outline,
            obscure: obscure,
            suffix: IconButton(
              tooltip: obscure
                  ? 'Tampilkan kata sandi'
                  : 'Sembunyikan kata sandi',
              onPressed: () => setState(() => obscure = !obscure),
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          Row(
            children: [
              Checkbox(
                value: remember,
                onChanged: (v) => setState(() => remember = v ?? false),
              ),
              Text(s.rememberMe),
              const Spacer(),
              TextButton(
                onPressed: () => context.push('/change-password'),
                child: Text(s.changePassword),
              ),
            ],
          ),
          AuthActionButton(
            label: s.login,
            busy: busy,
            onPressed: () => _submit(context, s),
          ),
          const SizedBox(height: 8),
          AuthOrDivider(),
          SocialAuthButton(onPressed: () => _google(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(s.noAccount),
              TextButton(
                onPressed: () => context.go('/register'),
                child: Text(s.registerNow),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, AppLocalizations s) async {
    if (!_validEmail(email.text) || password.text.isEmpty) {
      _message(s.invalidForm);
      return;
    }
    setState(() => busy = true);
    try {
      await ref
          .read(authControllerProvider)
          .signIn(email.text, password.text, remember);
      if (context.mounted) context.go('/home');
    } catch (error) {
      _message(appFailureMessage(s, error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _google(BuildContext context) async {
    setState(() => busy = true);
    try {
      await ref.read(authControllerProvider).signInWithGoogle();
      if (context.mounted) context.go('/home');
    } catch (error) {
      if (context.mounted) {
        _message(appFailureMessage(AppLocalizations.of(context), error));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  bool busy = false, obscure = true;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return AuthPage(
      title: s.registerTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthField(label: s.name, hint: s.enterName, controller: name),
          AuthField(
            label: s.email,
            hint: s.enterEmail,
            controller: email,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          AuthField(
            label: s.password,
            hint: s.enterPassword,
            controller: password,
            icon: Icons.lock_outline,
            obscure: obscure,
            suffix: IconButton(
              onPressed: () => setState(() => obscure = !obscure),
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          AuthActionButton(
            label: s.createAccount,
            busy: busy,
            onPressed: () => _submit(context, s),
          ),
          const SizedBox(height: 8),
          AuthOrDivider(),
          SocialAuthButton(onPressed: () => _google(context)),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, AppLocalizations s) async {
    if (name.text.trim().length < 3 ||
        !_validEmail(email.text) ||
        password.text.length < 8) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.invalidForm)));
      return;
    }
    setState(() => busy = true);
    try {
      await ref
          .read(authControllerProvider)
          .signUp(name.text, email.text, password.text);
      if (context.mounted) context.go('/home');
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(appFailureMessage(s, error))));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _google(BuildContext context) async {
    setState(() => busy = true);
    try {
      await ref.read(authControllerProvider).signInWithGoogle();
      if (context.mounted) context.go('/home');
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              appFailureMessage(AppLocalizations.of(context), error),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final email = TextEditingController(),
      old = TextEditingController(),
      next = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    email.dispose();
    old.dispose();
    next.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return AuthPage(
      title: s.changePasswordTitle,
      showIllustration: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthField(
            label: s.email,
            hint: s.enterEmail,
            controller: email,
            icon: Icons.mail_outline,
          ),
          AuthField(
            label: s.oldPassword,
            hint: s.enterOldPassword,
            controller: old,
            obscure: true,
            icon: Icons.lock_outline,
          ),
          AuthField(
            label: s.newPassword,
            hint: s.enterNewPassword,
            controller: next,
            obscure: true,
            icon: Icons.lock_outline,
          ),
          AuthField(
            label: s.repeatNewPassword,
            hint: s.enterNewPassword,
            controller: confirm,
            obscure: true,
            icon: Icons.lock_outline,
          ),
          AuthActionButton(
            label: s.saveNewPassword,
            busy: busy,
            onPressed: () => _submit(context, s),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, AppLocalizations s) async {
    if (!_validEmail(email.text) ||
        old.text.isEmpty ||
        next.text.length < 8 ||
        next.text == old.text ||
        next.text != confirm.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            next.text != confirm.text ? s.passwordMismatch : s.invalidForm,
          ),
        ),
      );
      return;
    }
    setState(() => busy = true);
    try {
      await ref
          .read(authControllerProvider)
          .changePassword(email.text, old.text, next.text);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.passwordChanged)));
        context.go('/login');
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_passwordChangeMessage(s, error))),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

String _passwordChangeMessage(AppLocalizations strings, Object error) {
  if (error is AppFailure && error.type == AppFailureType.invalidCredentials) {
    return strings.authCredentialsError;
  }
  return appFailureMessage(strings, error);
}

class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.child,
    this.showIllustration = true,
  });
  final String title;
  final Widget child;
  final bool showIllustration;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go('/onboarding'),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),
                  Image.asset(
                    'assets/images/brand/logo-pranata.png',
                    height: 34,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),
                child: Column(
                  children: [
                    if (showIllustration)
                      Image.asset(
                        'assets/images/auth/auth-illustration.png',
                        height: 160,
                        fit: BoxFit.contain,
                      ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: PranataColors.primary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    child,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef OnboardingPage = OnboardingScreen;
typedef AuthScaffold = AuthPage;
typedef AuthTextField = AuthField;
typedef PasswordField = AuthField;

class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.activePage});
  final int activePage;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(
      3,
      (index) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        width: activePage == index ? 22 : 9,
        height: 9,
        decoration: BoxDecoration(
          color: activePage == index
              ? PranataColors.primary
              : const Color(0xFFC8E6FF),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
  );
}

class AuthLink extends StatelessWidget {
  const AuthLink({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: PranataColors.primary,
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
    child: Text(label),
  );
}

class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.icon,
    this.suffix,
    this.obscure = false,
    this.keyboardType,
  });
  final String label, hint;
  final TextEditingController controller;
  final IconData? icon;
  final Widget? suffix;
  final bool obscure;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: PranataColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: icon == null ? null : Icon(icon),
              suffixIcon: suffix,
              filled: true,
              fillColor: const Color(0xFFFCFCFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFDADCE0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFDADCE0)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthActionButton extends StatelessWidget {
  const AuthActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });
  final String label;
  final VoidCallback onPressed;
  final bool busy;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: PranataColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: busy
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
    ),
  );
}

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(AppLocalizations.of(context).or),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

typedef OrDivider = AuthOrDivider;

class SocialAuthButton extends StatelessWidget {
  const SocialAuthButton({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Center(
    child: IconButton(
      onPressed: onPressed,
      tooltip: 'Google',
      constraints: const BoxConstraints.tightFor(width: 52, height: 52),
      icon: Image.asset(
        'assets/images/social/google-g.png',
        width: 28,
        height: 28,
        fit: BoxFit.contain,
      ),
    ),
  );
}

bool _validEmail(String value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
