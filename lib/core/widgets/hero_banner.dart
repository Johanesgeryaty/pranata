import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/colors.dart';
import 'pill_badge.dart';

class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            PranataColors.primaryGradientStart,
            PranataColors.primaryGradientEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: PranataColors.primary.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          const Positioned(
            right: -12,
            bottom: -10,
            child: Icon(
              Icons.balance_rounded,
              size: 112,
              color: PranataColors.watermark,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PillBadge(label: strings.homeHeroBadge),
              const SizedBox(height: 18),
              Text(
                strings.homeHeroTitle,
                style: Theme.of(context).textTheme.headlineLarge
                    ?.copyWith(color: Colors.white, height: 1.22),
              ),
              const SizedBox(height: 8),
              Text(
                strings.homeHeroDescription,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
