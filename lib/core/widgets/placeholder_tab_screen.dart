import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/colors.dart';
import 'pranata_app_bar.dart';

class PlaceholderTabScreen extends StatelessWidget {
  const PlaceholderTabScreen({
    required this.title,
    required this.icon,
    this.showBack = false,
    super.key,
  });

  final String title;
  final IconData icon;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);

    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          PranataAppBar(showBack: showBack),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(icon, size: 48, color: PranataColors.primary),
                    const SizedBox(height: 14),
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      strings.placeholderDescription,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: PranataColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
