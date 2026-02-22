import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class LoadingImageNetwork extends StatelessWidget {
  const LoadingImageNetwork(
    this.url, {
    super.key,
    this.radius = 0,
    this.height,
    this.width,
    this.constraints,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final BoxConstraints? constraints;
  final double? height;
  final double? width;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        constraints: constraints ?? BoxConstraints(minHeight: height ?? 0, minWidth: width ?? 0),
        color: AppColors.shimmerBase,
        child: url == null || url!.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(PhosphorIconsBold.image, size: 24, color: AppColors.neutral40),
                    const SizedBox(height: 4),
                    Text(
                      'Sedang diproses',
                      style: TextStyle(color: AppColors.neutral40, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : Image(
                image: NetworkImage(url!),
                width: width,
                height: height,
                fit: fit,
                loadingBuilder: (context, child, progress) =>
                    loading(child, progress: progress, height: height ?? 0, radius: radius),
                errorBuilder: (context, error, stackTrace) => Container(
                  width: width,
                  height: height,
                  color: AppColors.neutral20,
                  child: const Center(
                    child: Icon(PhosphorIconsBold.warningCircle, color: AppColors.neutral50),
                  ),
                ),
              ),
      ),
    );
  }

  static Widget loading(
    Widget child, {
    ImageChunkEvent? progress,
    double height = 0,
    double radius = 0,
  }) => progress == null
      ? child
      : AppShimmer(
          child: Skeleton(height: height, radius: radius),
        );
}
