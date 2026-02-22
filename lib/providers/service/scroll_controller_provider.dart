import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Provider;

final scrollControllerProvider = Provider.family.autoDispose<ScrollController, String>((ref, key) {
  final controller = ScrollController();
  ref.onDispose(controller.dispose);
  return controller;
});
