import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/pranata_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/legal_case.dart';
import '../controllers/case_providers.dart';

class CaseDetailScreen extends ConsumerWidget {
  const CaseDetailScreen({required this.caseId, super.key});

  final String caseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<List<LegalCase>> casesAsync = ref.watch(caseListProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const PranataAppBar(showBack: true),
            Expanded(
              child: casesAsync.when(
                data: (List<LegalCase> cases) {
                  final Iterable<LegalCase> matched = cases.where(
                    (LegalCase item) => item.id == caseId,
                  );
                  if (matched.isEmpty) {
                    return Center(child: Text(strings.homeLoadError));
                  }
                  final LegalCase legalCase = matched.first;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: <Widget>[
                      Text(
                        legalCase.categoryLabel,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: PranataColors.primary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        legalCase.title,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        strings.caseDetailTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        legalCase.summary,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: PranataColors.textSecondary),
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Chip(
                          label: Text(legalCase.legalChip),
                          backgroundColor: PranataColors.surfaceTint2,
                          side: BorderSide.none,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        strings.legalDisclaimerShort,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: PranataColors.textSecondary),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () => context.go('/chat'),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        label: Text(strings.caseDetailAskAi),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: PranataColors.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/letters'),
                        icon: const Icon(Icons.edit_document),
                        label: Text(strings.caseDetailMakeLetter),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          foregroundColor: PranataColors.primary,
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (Object error, StackTrace stackTrace) =>
                    Center(child: Text(strings.homeLoadError)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
