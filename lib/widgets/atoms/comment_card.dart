import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/models/comics/comic_comments.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/atoms/comment_textfield.dart';

class CommentCard extends StatefulWidget {
  const CommentCard({super.key, required this.comment, required this.comicId, this.onReply});

  final Comment comment;
  final int comicId;
  final VoidCallback? onReply;

  static Widget skeleton() => const AppShimmer(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Skeleton(
          height: 28,
          width: 28,
          radius: 9999, // circular avatar
        ),
        SizedBox(width: AppSpacing.family),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Skeleton(height: 14, width: 100), // name placeholder
              SizedBox(height: 8),
              Skeleton(height: 14, width: double.infinity), // comment line 1
              SizedBox(height: 6),
              Skeleton(height: 14, width: 220), // comment line 2 shorter
            ],
          ),
        ),
      ],
    ),
  );

  @override
  State<CommentCard> createState() => _CommentCardState();
}

class _CommentCardState extends State<CommentCard> {
  bool _showReplyField = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.family,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.neutral30,
              backgroundImage: widget.comment.user?.profilePhotoPath != null
                  ? NetworkImage(widget.comment.user!.profilePhotoPath!)
                  : null,
              child: widget.comment.user?.profilePhotoPath == null
                  ? Text(
                      (widget.comment.user?.fullName ?? '?')[0].toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.comment.user?.fullName ?? '', style: theme.textTheme.labelMedium),
                  Text(widget.comment.comment ?? '', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _showReplyField = !_showReplyField;
                      });
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Balas',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_showReplyField)
          Padding(
            padding: const EdgeInsets.only(left: 28, top: 8),
            child: CommentTextField(
              comicId: widget.comicId,
              parentId: widget.comment.id,
              hintText: 'Balas komentar...',
              onCommentAdded: () {
                setState(() {
                  _showReplyField = false;
                });
                widget.onReply?.call();
              },
            ),
          ),
        if (widget.comment.replies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 28, top: 8),
            child: Column(
              children: widget.comment.replies
                  .map(
                    (reply) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: CommentCard(
                        comment: reply,
                        comicId: widget.comicId,
                        onReply: widget.onReply,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }
}
