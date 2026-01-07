import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class BackgroundSelector extends StatelessWidget {
  final int? selectedColor;
  final Function(int?) onColorSelected;

  const BackgroundSelector({
    super.key,
    this.selectedColor,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Background Color',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // No color option
                _buildColorOption(
                  context,
                  null,
                  selectedColor == null,
                ),
                // Predefined colors
                ...AppColors.entryBackgrounds.map((color) {
                  return _buildColorOption(
                    context,
                    color.value,
                    selectedColor == color.value,
                  );
                }),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildColorOption(
    BuildContext context,
    int? colorValue,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () => onColorSelected(colorValue),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: colorValue != null ? Color(colorValue) : null,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: colorValue == null
            ? const Icon(
                Icons.format_color_reset,
                color: Colors.grey,
              )
            : isSelected
                ? const Icon(
                    Icons.check,
                    color: Colors.black54,
                  )
                : null,
      ),
    );
  }
}
