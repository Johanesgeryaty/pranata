import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/legal_case.dart';

class CaseCard extends StatelessWidget {
  const CaseCard({required this.legalCase, super.key});

  final LegalCase legalCase;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final (Color iconBackground, Color toneColor) = _toneColors(legalCase.tone);

    return Card(
      margin: EdgeInsets.zero,
      color: PranataColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: PranataColors.surfaceTint),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => context.push('/cases/${legalCase.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _caseIcon(legalCase.iconKey),
                      color: toneColor,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 5,
                      children: <Widget>[
                        Text(
                          legalCase.categoryLabel,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: toneColor),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: PranataColors.surfaceTint2,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            child: Text(
                              legalCase.legalChip,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: PranataColors.textSecondary,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 52),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      legalCase.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: PranataColors.textPrimary),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      legalCase.summary,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: PranataColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => context.push('/cases/${legalCase.id}'),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.chevron_right_rounded, size: 19),
                  label: Text(strings.homeReadSolution),
                  style: TextButton.styleFrom(
                    foregroundColor: PranataColors.primary,
                    minimumSize: const Size(48, 48),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _caseIcon(String iconKey) => switch (iconKey) {
    'land' => Icons.landscape_outlined,
    'phone_disabled' => Icons.phone_disabled_outlined,
    'badge' => Icons.badge_outlined,
    'shopping_cart' => Icons.shopping_cart_outlined,
    _ => Icons.info_outline_rounded,
  };

  (Color, Color) _toneColors(CaseTone tone) => switch (tone) {
    CaseTone.blue => (PranataColors.iconBlueSoft, PranataColors.primary),
    CaseTone.red => (PranataColors.dangerContainer, PranataColors.danger),
    CaseTone.yellow => (PranataColors.cautionContainer, PranataColors.caution),
  };
}
