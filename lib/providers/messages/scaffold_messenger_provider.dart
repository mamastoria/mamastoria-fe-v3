import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';

part 'scaffold_messenger_provider.g.dart';

@riverpod
class ScaffoldMessengerNotifier extends _$ScaffoldMessengerNotifier {
  ScaffoldMessengerState? get _scaffold => state.currentState;

  @override
  GlobalKey<ScaffoldMessengerState> build() => GlobalKey<ScaffoldMessengerState>();

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? show(
    String message, {
    AnimationStyle? snackBarAnimationStyle,
    SnackBarType type = SnackBarType.info,
  }) => _scaffold?.showSnackBar(
    SnackBar(
      content: Text(message, textAlign: TextAlign.center),
      backgroundColor: type.backgroundColor,
    ),
    snackBarAnimationStyle: snackBarAnimationStyle,
  );

  void remove() => _scaffold?.removeCurrentSnackBar();
}

enum SnackBarType { success, error, info }

extension SnackBarTypeX on SnackBarType {
  Color? get backgroundColor {
    switch (this) {
      case SnackBarType.success:
        return AppColors.primary;
      case SnackBarType.error:
        return AppColors.secondary;
      case SnackBarType.info:
        return Colors.blue;
    }
  }
}
