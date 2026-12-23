/// Spacing, radius and motion tokens from the Stitch design system.
library;

import 'package:flutter/animation.dart';

abstract final class AppSpacing {
  static const double xs = 4; // gutter-xs
  static const double sm = 8; // gutter-sm
  static const double md = 12; // gutter-md
  static const double lg = 16; // gutter-lg
  static const double xl = 24; // gutter-xl
  static const double section = 28;
  static const double pageMargin = 20;

  /// Minimum touch target height used by the design (buttons, pills).
  static const double minTouchTarget = 44;
}

abstract final class AppRadius {
  static const double sm = 6;
  static const double base = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 9999;
}

abstract final class AppMotion {
  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration surfaceEnter = Duration(milliseconds: 220);
  static const Duration surfaceExit = Duration(milliseconds: 150);

  static const Curve stateChangeCurve = Curves.easeOut;
  static const Curve surfaceEnterCurve = Cubic(0.2, 0, 0, 1);
  static const Curve surfaceExitCurve = Cubic(0.3, 0, 1, 1);
}
