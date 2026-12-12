import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';

class CompanionCard extends StatelessWidget {
  const CompanionCard({
    required this.label,
    required this.title,
    required this.description,
    super.key,
  });

  final String label;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PranataColors.surfaceTint2,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/home/pendampingan-dari-mockup.png',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              semanticLabel: label,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: PranataColors.primary),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600, height: 1.2),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: PranataColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
