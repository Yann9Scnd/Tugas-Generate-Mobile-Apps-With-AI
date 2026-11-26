import 'package:flutter/material.dart';

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  // Layout-specific
  static const double pageHorizontal = 16.0;
  static const double sectionGap = 24.0;
  static const double gridSpacing = 12.0;
  static const double cardRadius = 12.0;
  static const double buttonRadius = 999.0;
  static const double chipRadius = 8.0;
  static const double bottomSheetRadius = 16.0;

  // Insets helpers
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: pageHorizontal, vertical: sm);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(horizontal: lg, vertical: md);

  // Shadows
  static const List<BoxShadow> shadowLevel1 = [
    BoxShadow(
      color: Color(0x0F000000), // 6% black
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> shadowLevel2 = [
    BoxShadow(
      color: Color(0x14000000), // 8% black
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> shadowLevel3 = [
    BoxShadow(
      color: Color(0x1F000000), // 12% black
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}
