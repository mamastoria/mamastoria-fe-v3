import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';

class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.height,
    this.width,
    this.constraints,
    this.radius = 20,
    this.color,
  });

  final double? height;
  final double? width;
  final BoxConstraints? constraints;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: constraints,
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: color ?? AppColors.shimmerBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
