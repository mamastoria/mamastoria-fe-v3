import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/breakpoints.dart';
import 'package:mama_story_flutter/core/utils/breakpoints_util.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/widgets/molecules/filter_form.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class CustomSearchBar extends ConsumerStatefulWidget {
  const CustomSearchBar({
    super.key,
    required this.placeholder,
    required this.onApply,
    this.creatorPlaceholder,
  });

  final String placeholder;
  final VoidCallback onApply;
  final String? creatorPlaceholder;

  @override
  ConsumerState<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends ConsumerState<CustomSearchBar> {
  final _searchController = TextEditingController();
  final _showClear = ValueNotifier(false);
  bool _searchCreator = false;

  @override
  void initState() {
    _searchController.addListener(_handleTextChange);

    super.initState();
  }

  void _handleTextChange() {
    final isNotEmpty = _searchController.text.isNotEmpty;
    if (_showClear.value == isNotEmpty) return;
    _showClear.value = isNotEmpty;
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_handleTextChange)
      ..dispose();

    _showClear.dispose();

    super.dispose();
  }

  void _showBottomSheet() {
    final isDesktop = BreakpointsUtil.of(context).is5XL;
    if (isDesktop) {
      showAdaptiveDialog(
        context: context,
        useSafeArea: true,
        barrierDismissible: false,
        builder: (context) => Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.lg, maxHeight: 600),
            child: FilterForm(onApplyFilter: widget.onApply),
          ),
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext context) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          minChildSize: 0.75,
          maxChildSize: 0.75,
          builder: (builder, scrollController) =>
              FilterForm(scrollController: scrollController, onApplyFilter: widget.onApply),
        ),
      );
    }
  }

  void _handleSearch(String? text, [bool scroll = true]) {
    final query = ref.read(comicsQueryProvider);
    final notifier = ref.read(comicsQueryProvider.notifier);
    final value = text?.trim();

    if (scroll) widget.onApply();

    if (_searchCreator) {
      notifier.replace(
        query.copyWith(q: null, creator: (value == null || value.isEmpty) ? null : value),
      );
    } else {
      notifier.replace(
        query.copyWith(q: (value == null || value.isEmpty) ? null : value, creator: null),
      );
    }
  }

  void _switchMode(bool searchCreator) {
    if (_searchCreator == searchCreator) return;
    final query = ref.read(comicsQueryProvider);
    final notifier = ref.read(comicsQueryProvider.notifier);
    setState(() {
      _searchCreator = searchCreator;
    });
    _searchController.clear();
    notifier.replace(query.copyWith(q: null, creator: null));
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _searchController,
      onSubmitted: _handleSearch,
      decoration: InputDecoration(
        hintText: _searchCreator
            ? (widget.creatorPlaceholder ?? widget.placeholder)
            : widget.placeholder,
        prefixIcon: IconButton(
          onPressed: () => _handleSearch(_searchController.text),
          icon: const Icon(Icons.search),
        ),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder(
              valueListenable: _showClear,
              builder: (context, showClear, child) {
                return showClear
                    ? IconButton(
                        onPressed: () {
                          _searchController.text = '';
                          _handleSearch(null, false);
                        },
                        icon: const Icon(PhosphorIconsRegular.x),
                      )
                    : const SizedBox.shrink();
              },
            ),
            if (widget.creatorPlaceholder != null)
              PopupMenuButton<bool>(
                tooltip: _searchCreator ? 'Search creator' : 'Search story',
                onSelected: _switchMode,
                icon: Icon(_searchCreator ? Icons.person_search : Icons.menu_book),
                itemBuilder: (context) => [
                  PopupMenuItem(value: false, child: Text(widget.placeholder)),
                  PopupMenuItem(value: true, child: Text(widget.creatorPlaceholder!)),
                ],
              ),
            Consumer(
              builder: (context, ref, child) {
                final query = ref.watch(comicsQueryProvider);

                final isHaveFilter =
                    (query.genre != null && query.genre!.isNotEmpty) || query.sortBy != null;

                return IconButton(
                  style: isHaveFilter
                      ? IconButton.styleFrom(
                          foregroundColor: ColorScheme.of(context).onSurfaceVariant,
                        )
                      : null,
                  onPressed: _showBottomSheet,
                  icon: Icon(isHaveFilter ? Icons.filter_list_off : Icons.filter_list),
                );
              },
            ),
          ],
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
