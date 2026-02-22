import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

extension RouterContextExtension on BuildContext {
  void safePop() {
    if (canPop()) return pop();

    go('/');
  }
}
