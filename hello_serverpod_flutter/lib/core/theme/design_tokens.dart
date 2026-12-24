// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Brand colors shared by illustrations and workspace surfaces.
abstract final class AppPalette {
  static const Color deepIndigo = Color(0xFF27215D);
  static const Color midIndigo = Color(0xFF303C88);
  static const Color deepCyan = Color(0xFF17647D);
  static const Color paleCyan = Color(0xFFB9F2FA);
}

/// Shared spacing scale for consistent SaaS layout rhythm.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Shared border radius scale.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 999;
}

/// Subtle, modern shadows for cards and elevated SaaS panels.
abstract final class AppShadows {
  static List<BoxShadow> card(Brightness brightness) {
    if (brightness == Brightness.dark) return const [];
    return const [
      BoxShadow(
        color: Color(0x0A0F172A),
        blurRadius: 12,
        offset: Offset(0, 3),
      ),
      BoxShadow(
        color: Color(0x050F172A),
        blurRadius: 3,
        offset: Offset(0, 1),
      ),
    ];
  }
}
