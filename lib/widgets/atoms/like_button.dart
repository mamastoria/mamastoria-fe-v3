import 'dart:async' show Timer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/providers/comics/comic_detail_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class LikeButton extends ConsumerStatefulWidget {
  const LikeButton({super.key, this.isLiked = false, required this.comicId});

  final bool isLiked;
  final int comicId;

  static Widget skeleton() => const _LikeButtonSkeleton();

  @override
  ConsumerState<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends ConsumerState<LikeButton> {
  static Timer? _debounce;

  late bool _isLiked;

  @override
  void initState() {
    super.initState();

    _isLiked = widget.isLiked;
  }

  void _handleLike() {
    _debounce?.cancel();

    final newLiked = !_isLiked;

    _debounce = Timer(const Duration(milliseconds: 750), () => _debounceCallback(newLiked));

    setState(() {
      _isLiked = newLiked;
    });
  }

  void _debounceCallback(bool isLiked) {
    final notifier = ref.read(comicDetailProvider(widget.comicId).notifier);

    _isLiked ? notifier.like() : notifier.dislike();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IconButton(
      style: theme.filledButtonStyles.light.copyWith(
        foregroundColor: _isLiked ? const WidgetStatePropertyAll(AppColors.secondary) : null,
      ),
      onPressed: _handleLike,
      icon: const PhosphorIcon(PhosphorIconsFill.heart),
    );
  }
}

class _LikeButtonSkeleton extends StatelessWidget {
  const _LikeButtonSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IconButton(
      style: theme.filledButtonStyles.light,
      onPressed: null,
      icon: const PhosphorIcon(PhosphorIconsFill.heart),
    );
  }
}
