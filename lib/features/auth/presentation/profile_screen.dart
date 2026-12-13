import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/pranata_app_bar.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final session = ref.watch(authControllerProvider).session;
    return Scaffold(
      backgroundColor: PranataColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const PranataAppBar(showBack: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      strings.navProfile,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: PranataColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: PranataColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: PranataColors.surfaceTint2),
                      ),
                      child: Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: PranataColors.primary,
                            child: const Icon(
                              Icons.person_outline_rounded,
                              color: PranataColors.onPrimary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  session?.name ??
                                      strings.authProfileUnavailable,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: PranataColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                if (session != null) ...<Widget>[
                                  const SizedBox(height: 4),
                                  Text(
                                    session.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: PranataColors.textSecondary,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: _busy ? null : _signOut,
                      icon: _busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.logout_rounded),
                      label: Text(strings.authSignOut),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: PranataColors.primary,
                      ),
                    ),
                    const SizedBox(height: 26),
                    _sectionTitle(context, strings.profileAboutTitle),
                    const SizedBox(height: 8),
                    _informationCard(
                      context,
                      strings.profileAboutDisclaimer,
                      Icons.info_outline_rounded,
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle(context, strings.profilePrivacyTitle),
                    const SizedBox(height: 8),
                    _informationCard(
                      context,
                      strings.profilePrivacySummary,
                      Icons.privacy_tip_outlined,
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(strings.profileDeleteUnavailable),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Text(
    title,
    style: Theme.of(context).textTheme.titleMedium?.copyWith(
      color: PranataColors.textPrimary,
      fontWeight: FontWeight.w700,
    ),
  );

  Widget _informationCard(BuildContext context, String text, IconData icon) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: PranataColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: PranataColors.surfaceTint2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: PranataColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: PranataColors.textSecondary),
              ),
            ),
          ],
        ),
      );

  Future<void> _signOut() async {
    final strings = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider).signOut();
      if (mounted) context.go('/login');
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(appFailureMessage(strings, error))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
