// lib/core/constants/app_sizes.dart

class AppSizes {
  AppSizes._();

  // Minimum tap target — 56 dp exceeds WCAG 2.2 AA (24 dp) and the
  // Material floor (48 dp). Motor-impaired users miss sub-56 targets frequently.
  static const double minTapTarget = 56.0;

  // Primary action buttons on Home and Reader are extra-large.
  static const double primaryActionHeight = 96.0;

  // Text sizes (sp). These are BASE sizes; MediaQuery.textScaler is respected.
  static const double textXs = 14.0;
  static const double textSm = 16.0;
  static const double textMd = 18.0;
  static const double textLg = 22.0;
  static const double textXl = 28.0;
  static const double textQuestion = 28.0;  // Reader question default

  // Spacing
  static const double s1 = 4.0;
  static const double s2 = 8.0;
  static const double s3 = 12.0;
  static const double s4 = 16.0;
  static const double s5 = 24.0;
  static const double s6 = 32.0;
  static const double s7 = 48.0;

  // Focus outline
  static const double focusOutlineWidth = 3.0;

  // Radii
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
}
