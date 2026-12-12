import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/cases/presentation/screens/case_detail_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/auth_screens.dart';
import '../../features/letters/presentation/letters_screen.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/placeholder_tab_screen.dart';
import '../widgets/pranata_bottom_nav.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.read(authControllerProvider);
  unawaited(auth.initialize(notifyOnStart: false));
  final router = GoRouter(
    refreshListenable: auth,
    initialLocation: '/splash',
    redirect: (context, state) {
      if (!auth.ready) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }
      if (auth.startupFailed) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }
      final path = state.matchedLocation;
      if (path == '/splash') {
        return auth.isSignedIn
            ? '/home'
            : (auth.onboardingDone ? '/login' : '/onboarding');
      }
      final public =
          path == '/onboarding' ||
          path == '/login' ||
          path == '/register' ||
          path == '/change-password';
      if (!auth.isSignedIn && !public) {
        return auth.onboardingDone ? '/login' : '/onboarding';
      }
      if (auth.isSignedIn && public) return '/home';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        builder: (context, state) => _StartupScreen(auth: auth),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) => Scaffold(
              body: navigationShell,
              bottomNavigationBar: PranataBottomNav(
                navigationShell: navigationShell,
              ),
            ),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home',
                builder: (BuildContext context, GoRouterState state) =>
                    const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/chat',
                builder: (BuildContext context, GoRouterState state) {
                  final AppLocalizations strings = AppLocalizations.of(context);
                  return PlaceholderTabScreen(
                    title: strings.navChat,
                    icon: Icons.forum_outlined,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/scan',
                builder: (BuildContext context, GoRouterState state) {
                  final AppLocalizations strings = AppLocalizations.of(context);
                  return PlaceholderTabScreen(
                    title: strings.navScan,
                    icon: Icons.document_scanner_outlined,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/letters',
                builder: (BuildContext context, GoRouterState state) {
                  return LettersScreen(
                    initialType: state.uri.queryParameters['type'],
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/cases/:id',
        builder: (BuildContext context, GoRouterState state) =>
            CaseDetailScreen(caseId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/profile',
        builder: (BuildContext context, GoRouterState state) {
          final AppLocalizations strings = AppLocalizations.of(context);
          return PlaceholderTabScreen(
            title: strings.navProfile,
            icon: Icons.person_outline_rounded,
            showBack: true,
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _StartupScreen extends StatelessWidget {
  const _StartupScreen({required this.auth});
  final AuthController auth;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: auth,
    builder: (context, _) => Scaffold(
      body: Center(
        child: auth.startupFailed && !auth.startupRetrying
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      AppLocalizations.of(context).startupLoadError,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: auth.initialize,
                      icon: const Icon(Icons.refresh),
                      label: Text(AppLocalizations.of(context).letterRetry),
                    ),
                  ],
                ),
              )
            : const CircularProgressIndicator(),
      ),
    ),
  );
}
