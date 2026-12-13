import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/category_chips.dart';
import '../../../../core/widgets/hero_banner.dart';
import '../../../../core/widgets/note_card.dart';
import '../../../../core/widgets/service_card.dart';
import '../../../../core/widgets/pranata_app_bar.dart';
import '../../../../features/cases/domain/models/legal_case.dart';
import '../../../../features/cases/presentation/controllers/case_providers.dart';
import '../../../../features/cases/presentation/widgets/case_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/companion_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedCategory = 'all';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<List<LegalCase>> casesAsync = ref.watch(caseListProvider);
    final List<CategoryFilter> filters = <CategoryFilter>[
      CategoryFilter(id: 'all', label: strings.homeFilterAll),
      CategoryFilter(id: 'pinjol_utang', label: strings.homeFilterDebt),
      CategoryFilter(id: 'ketenagakerjaan', label: strings.homeFilterWork),
      CategoryFilter(id: 'agraria_waris', label: strings.homeFilterLand),
      CategoryFilter(id: 'penipuan_digital', label: strings.homeFilterScam),
    ];

    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          const PranataAppBar(),
          Expanded(
            child: CustomScrollView(
              key: const PageStorageKey<String>('home-scroll'),
              slivers: <Widget>[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  sliver: SliverList.list(
                    children: <Widget>[
                      const HeroBanner(),
                      const SizedBox(height: 30),
                      _SectionHeading(
                        icon: Icons.apps_rounded,
                        iconColor: PranataColors.primary,
                        title: strings.homeServicesTitle,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: ServiceCard(
                              icon: Icons.edit_note_rounded,
                              iconBackground: PranataColors.accentYellow,
                              title: strings.homeLetterServiceTitle,
                              description: strings.homeLetterServiceDescription,
                              onTap: () => context.go('/letters'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ServiceCard(
                              icon: Icons.document_scanner_outlined,
                              iconBackground: PranataColors.secondaryLight,
                              title: strings.homeScanServiceTitle,
                              description: strings.homeScanServiceDescription,
                              onTap: () => context.go('/scan'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ServiceRowCard(
                        title: strings.homeChatServiceTitle,
                        description: strings.homeChatServiceDescription,
                        onTap: () => context.go('/chat'),
                      ),
                      const SizedBox(height: 34),
                      CompanionCard(
                        label: strings.homeCompanionLabel,
                        title: strings.homeCompanionTitle,
                        description: strings.homeCompanionDescription,
                      ),
                      const SizedBox(height: 30),
                      _SectionHeading(
                        icon: Icons.query_stats_rounded,
                        iconColor: PranataColors.noteAccent,
                        title: strings.homeCasesTitle,
                      ),
                      const SizedBox(height: 12),
                      CategoryChips(
                        categories: filters,
                        selectedId: _selectedCategory,
                        onSelected: (String category) {
                          setState(() => _selectedCategory = category);
                        },
                      ),
                      const SizedBox(height: 12),
                      casesAsync.when(
                        data: (List<LegalCase> cases) {
                          final List<LegalCase> visibleCases =
                              _selectedCategory == 'all'
                              ? cases
                              : cases
                                    .where(
                                      (LegalCase item) =>
                                          item.category == _selectedCategory,
                                    )
                                    .toList(growable: false);

                          if (visibleCases.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Text(
                                strings.homeEmptyCases,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            );
                          }

                          return Column(
                            children: <Widget>[
                              for (final LegalCase item
                                  in visibleCases) ...<Widget>[
                                CaseCard(legalCase: item),
                                const SizedBox(height: 12),
                              ],
                            ],
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (Object error, StackTrace stackTrace) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  strings.homeLoadError,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    ref.invalidate(caseListProvider),
                                child: Text(strings.homeRetry),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const NoteCard(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.iconColor,
    required this.title,
  });

  final IconData icon;
  final Color iconColor;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      ],
    );
  }
}
