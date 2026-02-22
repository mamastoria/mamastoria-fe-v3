import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class CreatorSearchField extends ConsumerStatefulWidget {
  const CreatorSearchField({super.key, this.onSearch});

  final VoidCallback? onSearch;

  @override
  ConsumerState<CreatorSearchField> createState() => _CreatorSearchFieldState();
}

class _CreatorSearchFieldState extends ConsumerState<CreatorSearchField> {
  late TextEditingController _controller;
  late ValueNotifier<bool> _showClear;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _showClear = ValueNotifier(false);
    _controller.addListener(_onTextChange);
  }

  void _onTextChange() {
    final hasText = _controller.text.isNotEmpty;
    if (_showClear.value != hasText) {
      _showClear.value = hasText;
    }
  }

  void _handleSearch(String value) {
    final query = ref.read(comicsQueryProvider);
    final notifier = ref.read(comicsQueryProvider.notifier);

    notifier.replace(query.copyWith(creator: value.isEmpty ? null : value));
    widget.onSearch?.call();
  }

  void _handleClear() {
    _controller.clear();
    _handleSearch('');
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTextChange)
      ..dispose();
    _showClear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.padding,
        vertical: 4,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onSubmitted: _handleSearch,
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: t.searchPlaceholderCreator,
                  hintStyle: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.outline,
                  ),
                  prefixIcon: Icon(
                    PhosphorIconsRegular.magnifyingGlass,
                    color: theme.colorScheme.primary,
                    size: 18,
                  ),
                  suffixIcon: ValueListenableBuilder(
                    valueListenable: _showClear,
                    builder: (context, showClear, child) {
                      return showClear
                          ? IconButton(
                              icon: const Icon(PhosphorIconsRegular.x, size: 16),
                              onPressed: _handleClear,
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                  isDense: true,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(width: 2),
            SizedBox(
              height: 32,
              child: ElevatedButton(
                onPressed: () => _handleSearch(_controller.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  t.buttonSearch,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
