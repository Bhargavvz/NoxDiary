import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';

/// Widget for rendering markdown content with custom styling
class MarkdownPreviewWidget extends StatelessWidget {
  final String content;
  final ScrollController? scrollController;
  final bool selectable;
  final EdgeInsetsGeometry? padding;

  const MarkdownPreviewWidget({
    super.key,
    required this.content,
    this.scrollController,
    this.selectable = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Markdown(
      data: content.isEmpty ? '_Start writing to see preview..._' : content,
      controller: scrollController,
      selectable: selectable,
      padding: padding ?? const EdgeInsets.all(16),
      styleSheet: _buildStyleSheet(theme, isDark),
      onTapLink: (text, href, title) {
        if (href != null) {
          _launchUrl(href);
        }
      },
      builders: {
        'code': _CodeBlockBuilder(),
      },
    );
  }

  MarkdownStyleSheet _buildStyleSheet(ThemeData theme, bool isDark) {
    return MarkdownStyleSheet(
      // Paragraphs
      p: theme.textTheme.bodyLarge?.copyWith(
        height: 1.6,
        color: theme.colorScheme.onSurface,
      ),
      pPadding: const EdgeInsets.only(bottom: 12),
      
      // Headings
      h1: theme.textTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
      ),
      h1Padding: const EdgeInsets.only(top: 24, bottom: 12),
      
      h2: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
      ),
      h2Padding: const EdgeInsets.only(top: 20, bottom: 10),
      
      h3: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurface,
      ),
      h3Padding: const EdgeInsets.only(top: 16, bottom: 8),
      
      h4: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurface,
      ),
      h4Padding: const EdgeInsets.only(top: 12, bottom: 6),
      
      h5: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurface,
      ),
      h5Padding: const EdgeInsets.only(top: 8, bottom: 4),
      
      h6: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurface.withOpacity(0.8),
      ),
      h6Padding: const EdgeInsets.only(top: 6, bottom: 4),
      
      // Emphasis
      em: TextStyle(
        fontStyle: FontStyle.italic,
        color: theme.colorScheme.onSurface,
      ),
      strong: TextStyle(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
      ),
      del: TextStyle(
        decoration: TextDecoration.lineThrough,
        color: theme.colorScheme.onSurface.withOpacity(0.6),
      ),
      
      // Links
      a: TextStyle(
        color: theme.colorScheme.primary,
        decoration: TextDecoration.underline,
      ),
      
      // Lists
      listBullet: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.primary,
      ),
      listIndent: 24,
      listBulletPadding: const EdgeInsets.only(right: 8),
      
      // Blockquotes
      blockquote: theme.textTheme.bodyLarge?.copyWith(
        fontStyle: FontStyle.italic,
        color: theme.colorScheme.onSurface.withOpacity(0.8),
      ),
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: theme.colorScheme.primary.withOpacity(0.5),
            width: 4,
          ),
        ),
      ),
      blockquotePadding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
      
      // Code
      code: TextStyle(
        fontFamily: 'monospace',
        fontSize: 14,
        color: isDark ? Colors.orange.shade300 : Colors.orange.shade800,
        backgroundColor: isDark
            ? Colors.grey.shade800
            : Colors.grey.shade200,
      ),
      codeblockDecoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      codeblockPadding: const EdgeInsets.all(16),
      
      // Horizontal rule
      horizontalRuleDecoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      
      // Table
      tableHead: TextStyle(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
      ),
      tableBody: TextStyle(
        color: theme.colorScheme.onSurface,
      ),
      tableBorder: TableBorder.all(
        color: theme.colorScheme.outline.withOpacity(0.3),
        width: 1,
      ),
      tableHeadAlign: TextAlign.center,
      tableCellsPadding: const EdgeInsets.all(8),
      
      // Checkbox
      checkbox: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.primary,
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

/// Custom builder for code blocks with copy functionality
class _CodeBlockBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(element, TextStyle? preferredStyle) {
    return null; // Use default styling
  }
}

/// Toolbar widget for markdown editing
class MarkdownToolbar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback? onPreviewToggle;
  final bool isPreviewMode;

  const MarkdownToolbar({
    super.key,
    required this.controller,
    this.onPreviewToggle,
    this.isPreviewMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _ToolbarButton(
              icon: Icons.format_bold,
              tooltip: 'Bold',
              onPressed: () => _wrapSelection('**'),
            ),
            _ToolbarButton(
              icon: Icons.format_italic,
              tooltip: 'Italic',
              onPressed: () => _wrapSelection('_'),
            ),
            _ToolbarButton(
              icon: Icons.format_strikethrough,
              tooltip: 'Strikethrough',
              onPressed: () => _wrapSelection('~~'),
            ),
            const _ToolbarDivider(),
            _ToolbarButton(
              icon: Icons.title,
              tooltip: 'Heading',
              onPressed: () => _insertPrefix('## '),
            ),
            _ToolbarButton(
              icon: Icons.format_quote,
              tooltip: 'Quote',
              onPressed: () => _insertPrefix('> '),
            ),
            _ToolbarButton(
              icon: Icons.code,
              tooltip: 'Code',
              onPressed: () => _wrapSelection('`'),
            ),
            const _ToolbarDivider(),
            _ToolbarButton(
              icon: Icons.format_list_bulleted,
              tooltip: 'Bullet List',
              onPressed: () => _insertPrefix('- '),
            ),
            _ToolbarButton(
              icon: Icons.format_list_numbered,
              tooltip: 'Numbered List',
              onPressed: () => _insertPrefix('1. '),
            ),
            _ToolbarButton(
              icon: Icons.check_box_outlined,
              tooltip: 'Checkbox',
              onPressed: () => _insertPrefix('- [ ] '),
            ),
            const _ToolbarDivider(),
            _ToolbarButton(
              icon: Icons.link,
              tooltip: 'Link',
              onPressed: _insertLink,
            ),
            _ToolbarButton(
              icon: Icons.horizontal_rule,
              tooltip: 'Horizontal Rule',
              onPressed: () => _insertText('\n---\n'),
            ),
            const _ToolbarDivider(),
            _ToolbarButton(
              icon: isPreviewMode ? Icons.edit : Icons.preview,
              tooltip: isPreviewMode ? 'Edit' : 'Preview',
              onPressed: onPreviewToggle,
              isActive: isPreviewMode,
            ),
          ],
        ),
      ),
    );
  }

  void _wrapSelection(String wrapper) {
    final text = controller.text;
    final selection = controller.selection;

    if (selection.isValid && !selection.isCollapsed) {
      final selectedText = text.substring(selection.start, selection.end);
      final newText = '$wrapper$selectedText$wrapper';
      controller.value = controller.value.copyWith(
        text: text.replaceRange(selection.start, selection.end, newText),
        selection: TextSelection.collapsed(
          offset: selection.start + newText.length,
        ),
      );
    } else {
      final cursorPos = selection.baseOffset;
      controller.value = controller.value.copyWith(
        text: text.replaceRange(cursorPos, cursorPos, '$wrapper$wrapper'),
        selection: TextSelection.collapsed(
          offset: cursorPos + wrapper.length,
        ),
      );
    }
  }

  void _insertPrefix(String prefix) {
    final text = controller.text;
    final selection = controller.selection;
    final cursorPos = selection.baseOffset;

    // Find the start of the current line
    int lineStart = cursorPos;
    while (lineStart > 0 && text[lineStart - 1] != '\n') {
      lineStart--;
    }

    controller.value = controller.value.copyWith(
      text: text.replaceRange(lineStart, lineStart, prefix),
      selection: TextSelection.collapsed(
        offset: cursorPos + prefix.length,
      ),
    );
  }

  void _insertText(String insert) {
    final text = controller.text;
    final selection = controller.selection;
    final cursorPos = selection.baseOffset;

    controller.value = controller.value.copyWith(
      text: text.replaceRange(cursorPos, cursorPos, insert),
      selection: TextSelection.collapsed(
        offset: cursorPos + insert.length,
      ),
    );
  }

  void _insertLink() {
    final text = controller.text;
    final selection = controller.selection;
    final cursorPos = selection.baseOffset;

    if (selection.isValid && !selection.isCollapsed) {
      final selectedText = text.substring(selection.start, selection.end);
      final newText = '[$selectedText](url)';
      controller.value = controller.value.copyWith(
        text: text.replaceRange(selection.start, selection.end, newText),
        selection: TextSelection(
          baseOffset: selection.start + selectedText.length + 3,
          extentOffset: selection.start + newText.length - 1,
        ),
      );
    } else {
      const insert = '[text](url)';
      controller.value = controller.value.copyWith(
        text: text.replaceRange(cursorPos, cursorPos, insert),
        selection: TextSelection(
          baseOffset: cursorPos + 1,
          extentOffset: cursorPos + 5,
        ),
      );
    }
  }
}

class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isActive;

  const _ToolbarButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isActive
            ? theme.colorScheme.primaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              size: 20,
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolbarDivider extends StatelessWidget {
  const _ToolbarDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 1,
      height: 20,
      color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
    );
  }
}
