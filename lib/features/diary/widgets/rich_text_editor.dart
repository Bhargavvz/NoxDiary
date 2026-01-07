import 'package:flutter/material.dart';

class RichTextEditor extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final Color? textColor;

  const RichTextEditor({
    super.key,
    required this.controller,
    required this.onChanged,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveTextColor = textColor ?? theme.textTheme.bodyLarge?.color;
    final effectiveHintColor = textColor?.withOpacity(0.5) ?? theme.hintColor;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: null,
      minLines: 10,
      style: theme.textTheme.bodyLarge?.copyWith(
        height: 1.8,
        color: effectiveTextColor,
      ),
      decoration: InputDecoration(
        hintText: 'What\'s on your mind today?',
        hintStyle: theme.textTheme.bodyLarge?.copyWith(
          color: effectiveHintColor,
          height: 1.8,
        ),
        border: InputBorder.none,
        filled: false,
      ),
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
    );
  }
}

