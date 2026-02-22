/// Flutter responsive breakpoints based on a base `rem` unit.
/// Equivalent to CSS container queries.
///
/// Default: 1rem = 16px
abstract class Breakpoints {
  /// Base unit (1rem = 16px by default)
  static const double rem = 16.0;

  /// 256px
  static const double x3s = 16 * rem;

  /// 288px
  static const double x2s = 18 * rem;

  /// 320px
  static const double xs = 20 * rem;

  /// 384px
  static const double sm = 24 * rem;

  /// 448px
  static const double md = 28 * rem;

  /// 512px
  static const double lg = 32 * rem;

  /// 576px
  static const double xl = 36 * rem;

  /// 672px
  static const double x2l = 42 * rem;

  /// 768px
  static const double x3l = 48 * rem;

  /// 896px
  static const double x4l = 56 * rem;

  /// 1024px
  static const double x5l = 64 * rem;

  /// 1152px
  static const double x6l = 72 * rem;

  /// 1280px
  static const double x7l = 80 * rem;
}
