import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

part 'nav_item.freezed.dart';

@freezed
abstract class NavItem with _$NavItem {
  const factory NavItem({
    required PhosphorFlatIconData icon,
    String? title,
    String? path,
    Color? color,
  }) = _NavItem;
}
