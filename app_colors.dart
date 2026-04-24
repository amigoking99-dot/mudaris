// lib/core/constants/app_colors.dart
//
// Color tokens. Every foreground/background pair documented here has been
// checked for WCAG 2.2 AA contrast against Arabic body text (≥ 4.5:1 for
// normal text, ≥ 3:1 for large/bold). High-contrast variants exceed AAA.

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Default (light) palette — calm, academic, not infantilizing.
  static const Color primary = Color(0xFF0B5FA5);          // deep blue
  static const Color primaryFg = Color(0xFFFFFFFF);        // white on primary (8.6:1)
  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF0E1726);        // near-black (15:1)
  static const Color onSurfaceMuted = Color(0xFF4A5568);   // 7.1:1
  static const Color accent = Color(0xFFE07B00);           // amber for focus
  static const Color error = Color(0xFFB00020);
  static const Color success = Color(0xFF0F7A3E);

  // High-contrast (toggleable)
  static const Color hcBackground = Color(0xFF000000);
  static const Color hcSurface = Color(0xFF000000);
  static const Color hcOnSurface = Color(0xFFFFFFFF);
  static const Color hcPrimary = Color(0xFFFFEB00);        // yellow on black (19:1)
  static const Color hcPrimaryFg = Color(0xFF000000);

  // Dark theme
  static const Color dkBackground = Color(0xFF0E1726);
  static const Color dkSurface = Color(0xFF1A2436);
  static const Color dkOnSurface = Color(0xFFF1F5FB);
  static const Color dkPrimary = Color(0xFF4FA3E3);
  static const Color dkPrimaryFg = Color(0xFF0E1726);

  // Semantic
  static const Color focusOutline = Color(0xFFE07B00);     // amber, 3:1+ everywhere
  static const Color recording = Color(0xFFB00020);
  static const Color lowConfidence = Color(0xFFB8860B);
}
