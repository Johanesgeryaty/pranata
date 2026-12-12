import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';

class CategoryFilter {
  const CategoryFilter({required this.id, required this.label});

  final String id;
  final String label;
}

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    super.key,
  });

  final List<CategoryFilter> categories;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final CategoryFilter category = categories[index];
          final bool isSelected = category.id == selectedId;

          return Semantics(
            button: true,
            selected: isSelected,
            label: category.label,
            child: ChoiceChip(
              label: Text(category.label),
              selected: isSelected,
              onSelected: (bool selected) {
                if (selected) onSelected(category.id);
              },
              showCheckmark: false,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : PranataColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 14,
              ),
              backgroundColor: PranataColors.surfaceTint2,
              selectedColor: PranataColors.primary,
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          );
        },
      ),
    );
  }
}
