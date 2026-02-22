import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/breakpoints.dart';

enum ScreenBreakpoint { x3s, x2s, xs, sm, md, lg, xl, x2l, x3l, x4l, x5l, x6l, x7l }

class BreakpointsUtil {
  BreakpointsUtil(this._width);

  factory BreakpointsUtil.of(BuildContext context) =>
      BreakpointsUtil(MediaQuery.of(context).size.width);

  final double _width;

  bool get is3XS => _width >= Breakpoints.x3s;
  bool get is2XS => _width >= Breakpoints.x2s;
  bool get isXS => _width >= Breakpoints.xs;
  bool get isSM => _width >= Breakpoints.sm;
  bool get isMD => _width >= Breakpoints.md;
  bool get isLG => _width >= Breakpoints.lg;
  bool get isXL => _width >= Breakpoints.xl;
  bool get is2XL => _width >= Breakpoints.x2l;
  bool get is3XL => _width >= Breakpoints.x3l;
  bool get is4XL => _width >= Breakpoints.x4l;
  bool get is5XL => _width >= Breakpoints.x5l;
  bool get is6XL => _width >= Breakpoints.x6l;
  bool get is7XL => _width >= Breakpoints.x7l;

  static ScreenBreakpoint fromWidth(double width) {
    if (width >= Breakpoints.x7l) return ScreenBreakpoint.x7l;
    if (width >= Breakpoints.x6l) return ScreenBreakpoint.x6l;
    if (width >= Breakpoints.x5l) return ScreenBreakpoint.x5l;
    if (width >= Breakpoints.x4l) return ScreenBreakpoint.x4l;
    if (width >= Breakpoints.x3l) return ScreenBreakpoint.x3l;
    if (width >= Breakpoints.x2l) return ScreenBreakpoint.x2l;
    if (width >= Breakpoints.xl) return ScreenBreakpoint.xl;
    if (width >= Breakpoints.lg) return ScreenBreakpoint.lg;
    if (width >= Breakpoints.md) return ScreenBreakpoint.md;
    if (width >= Breakpoints.sm) return ScreenBreakpoint.sm;
    if (width >= Breakpoints.xs) return ScreenBreakpoint.xs;
    if (width >= Breakpoints.x2s) return ScreenBreakpoint.x2s;
    return ScreenBreakpoint.x3s;
  }
}
