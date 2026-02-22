import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/models/comics/comic_comments.dart';
import 'package:mama_story_flutter/providers/comics/comic_comments_provider.dart';
import 'package:mama_story_flutter/providers/social_features_provider.dart';
import 'package:mama_story_flutter/widgets/organisms/social_safety_dialogs.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class CommentTextField extends ConsumerStatefulWidget {
  const CommentTextField({
    super.key,
    required this.comicId,
    this.parentId,
    this.hintText,
    this.onCommentAdded,
  });

  final int comicId;
  final int? parentId;
  final String? hintText;
  final VoidCallback? onCommentAdded;

  @override
  ConsumerState<CommentTextField> createState() => _CommentTextFieldState();
}

class _CommentTextFieldState extends ConsumerState<CommentTextField> {
  final _controller = TextEditingController();
  final _node = FocusNode();

  final _showSuffixIcon = ValueNotifier(false);

  @override
  void initState() {
    super.initState();

    _node.addListener(_handleStateChange);
    _controller.addListener(_handleStateChange);
  }

  void _handleStateChange() {
    // Show button if focused OR if there is text entered
    _showSuffixIcon.value = _node.hasFocus || _controller.text.isNotEmpty;
  }

  @override
  void dispose() {
    _node.removeListener(_handleStateChange);
    _node.dispose();

    _controller.removeListener(_handleStateChange);
    _controller.dispose();

    _showSuffixIcon.dispose();

    super.dispose();
  }

  Future<void> _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // Check Social Features
    final socialEnabled = ref.read(socialFeaturesProvider);
    if (!socialEnabled) {
      if (!mounted) return;
      
      // 1. Show Safety Reminder
      await showDialog(
        context: context,
        builder: (context) => SafetyReminderDialog(
          onAccept: () {
             // 2. Show Parental Gate
             showDialog(
               context: context,
               builder: (context) => ParentalGateDialog(
                 onSuccess: () async {
                   // 3. Enable Feature
                   await ref.read(socialFeaturesProvider.notifier).setEnabled(true);
                   // 4. Send Comment (retry)
                   if (mounted) {
                     _handleSend();
                   }
                 },
               ),
             );
          },
        ),
      );
      return;
    }

    // Dismiss keyboard locally for better UX? Optional.
    // _node.unfocus();

    try {
      await ComicCommentsNotifier.addComment.run(ref, (tsx) async {
        final comments = tsx.get(comicCommentsProvider(widget.comicId).notifier);
        return await comments.add(ComicCommentsBody(comment: text, parentId: widget.parentId));
      });

      if (mounted) {
        _controller.clear();
        widget.onCommentAdded?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal mengirim komentar: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final addState = ref.watch(ComicCommentsNotifier.addComment);

    return TextField(
      controller: _controller,
      focusNode: _node,
      enabled: !addState.isPending,
      decoration: InputDecoration(
        hintText: widget.hintText ?? t.comicDetailAddComment,
        border: const UnderlineInputBorder(),
        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.padding),
          child: PhosphorIcon(PhosphorIconsFill.chats, size: 24),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 24),
        suffixIcon: ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, child) => IconButton(
            onPressed: addState.isPending || value.text.trim().isEmpty ? null : _handleSend,
            icon: addState.isPending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(PhosphorIconsFill.paperPlaneRight),
            style: IconButton.styleFrom(foregroundColor: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
