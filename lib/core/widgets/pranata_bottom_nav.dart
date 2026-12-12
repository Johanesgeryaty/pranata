import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class PranataBottomNav extends StatelessWidget {
  const PranataBottomNav({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);

    return NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (int index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: <NavigationDestination>[
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: strings.navHome,
        ),
        NavigationDestination(
          icon: const Icon(Icons.forum_outlined),
          selectedIcon: const Icon(Icons.forum_rounded),
          label: strings.navChat,
        ),
        NavigationDestination(
          icon: const Icon(Icons.document_scanner_outlined),
          selectedIcon: const Icon(Icons.document_scanner_rounded),
          label: strings.navScan,
        ),
        NavigationDestination(
          icon: const Icon(Icons.edit_document),
          selectedIcon: const Icon(Icons.edit_document),
          label: strings.navLetters,
        ),
      ],
    );
  }
}
