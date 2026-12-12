import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/colors.dart';

class PranataAppBar extends StatelessWidget {
  const PranataAppBar({this.showBack = false, super.key});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);

    return SizedBox(
      height: 68,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            if (showBack)
              IconButton(
                onPressed: () => context.pop(),
                tooltip: strings.back,
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            Image.asset(
              'assets/images/brand/logo-pranata.png',
              width: 108,
              semanticLabel: strings.appTitle,
            ),
            if (showBack)
              const SizedBox(width: 48)
            else
              IconButton.filled(
                onPressed: () => context.push('/profile'),
                tooltip: strings.navProfile,
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: PranataColors.primary,
                  foregroundColor: PranataColors.onPrimary,
                ),
                icon: const Icon(Icons.person_outline_rounded),
              ),
          ],
        ),
      ),
    );
  }
}
