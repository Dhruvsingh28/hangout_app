import 'dart:math' as math;

/// Layout breakpoints shared by every screen.
abstract final class Responsive {
  static const double tablet = 680;
  static const double desktop = 1080;

  /// Content stops growing past this and gets centred instead.
  static const double maxContentWidth = 1120;
  static const double maxFormWidth = 560;

  static int columnsFor(double width) {
    if (width >= desktop) return 3;
    if (width >= tablet) return 2;
    return 1;
  }

  /// Side padding that keeps content within [maxContentWidth].
  static double sidePadding(double width) {
    return math.max(16, (width - maxContentWidth) / 2);
  }
}
