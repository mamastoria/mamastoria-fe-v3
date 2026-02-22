import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';

class ButtonProgressIndicator extends StatelessWidget {
  const ButtonProgressIndicator({
    super.key,
    required this.loading,
    required this.child,
    this.size = 24,
    this.type = ButtonProgressIndicatorType.replace,
    this.color,
  });

  final Widget child;
  final bool loading;
  final Color? color;
  final double? size;
  final ButtonProgressIndicatorType? type;

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);

    return switch (type) {
      ButtonProgressIndicatorType.inline => Row(
        spacing: AppSpacing.family,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [child, if (loading) _buildProgress(cs)],
      ),
      _ => loading ? _buildProgress(cs) : child,
    };
  }

  Widget _buildProgress(ColorScheme cs) {
    return SizedBox(
      height: size,
      width: size,
      child: CircularProgressIndicator(color: color ?? cs.surface, strokeWidth: 2),
    );
  }
}

enum ButtonProgressIndicatorType { replace, inline }
