import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ComicProgress {
  const ComicProgress({
    required this.id,
    required this.title,
    required this.statusLabel,
    required this.progress,
    this.coverUrl,
    this.subtitle,
    this.totalViews,
    this.totalLikes,
    this.showProgress = true,
    this.onTap,
    this.onDelete,
    this.onPrivacyToggle,
    this.isPrivate = false,
  });

  final int? id;
  final String title;
  final String statusLabel;
  final double progress;
  final String? coverUrl;
  final String? subtitle;
  final int? totalViews;
  final int? totalLikes;
  final bool showProgress;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onPrivacyToggle;
  final bool isPrivate;

  String get progressText => '${(progress.clamp(0.0, 1.0) * 100).round()}%';
}

class ComicProgressCard extends StatelessWidget {
  const ComicProgressCard({super.key, required this.comic, required this.accentColor, this.onTap});

  final ComicProgress comic;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.family),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: accentColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Thumbnail(url: comic.coverUrl, accentColor: accentColor),
          const SizedBox(height: 5),
          Text(
            comic.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.neutral70,
            ),
          ),
          const SizedBox(height: 4),
          if (comic.subtitle != null)
            Text(
              comic.subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral50),
            ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              comic.statusLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(height: 5),
          if (comic.showProgress) ...[
            LinearProgressIndicator(
              value: comic.progress.clamp(0.0, 1.0),
              backgroundColor: AppColors.neutral20,
              color: accentColor,
              minHeight: 6,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context) != null && AppLocalizations.of(context)!.localeName == 'en' ? 'Progress' : 'Progres',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.neutral50,
                    fontSize: 9,
                  ),
                ),
                Text(
                  comic.progressText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              spacing: AppSpacing.family,
              children: [
                if (comic.totalViews != null)
                  _StatPill(
                    icon: PhosphorIconsFill.eye,
                    value: comic.totalViews!,
                    color: accentColor,
                  ),
                if (comic.totalLikes != null)
                  _StatPill(
                    icon: PhosphorIconsFill.heart,
                    value: comic.totalLikes!,
                    color: accentColor,
                  ),
              ],
            ),
          ],

          const SizedBox(height: 10),
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 30,
                  child: OutlinedButton(
                    onPressed: comic.onTap ?? onTap,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: accentColor),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      AppLocalizations.of(context)?.commonSeeMore ?? "Detail",
                      style: TextStyle(fontSize: 11, color: accentColor),
                    ),
                  ),
                ),
              ),
              if (comic.onPrivacyToggle != null) ...[
                const SizedBox(width: 8),
                SizedBox(
                  height: 30,
                  width: 30,
                  child: IconButton(
                    onPressed: comic.onPrivacyToggle,
                    padding: EdgeInsets.zero,
                    color: comic.isPrivate ? Colors.red : Colors.green,
                    style: IconButton.styleFrom(
                      backgroundColor: comic.isPrivate
                          ? Colors.red.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: Icon(
                      comic.isPrivate ? PhosphorIconsFill.lock : PhosphorIconsFill.lockOpen,
                      size: 14,
                    ),
                  ),
                ),
              ],
              if (comic.onDelete != null) ...[
                const SizedBox(width: 8),
                SizedBox(
                  height: 30,
                  width: 30,
                  child: IconButton(
                    onPressed: comic.onDelete,
                    padding: EdgeInsets.zero,
                    color: Colors.red,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.red.withOpacity(0.1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(PhosphorIconsRegular.trash, size: 14),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );

    return InkWell(
      onTap: comic.onTap ?? onTap,
      borderRadius: BorderRadius.circular(14),
      child: card,
    );
  }

  static Widget skeleton() => AppShimmer(
    child: Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: AppColors.shimmerBase,
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  );
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url, required this.accentColor});

  final String? url;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        height: 90,
        decoration: BoxDecoration(
          color: accentColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accentColor.withOpacity(0.16)),
        ),
        child: LoadingImageNetwork(url, fit: BoxFit.cover, radius: 12),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.icon, required this.value, required this.color});

  final IconData icon;
  final int value;
  final Color color;

  String _formatValue(int value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(value >= 10000000 ? 0 : 1)}M';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(value >= 10000 ? 0 : 1)}k';
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(icon, size: 14, color: color),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _formatValue(value),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
