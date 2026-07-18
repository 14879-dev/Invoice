import 'package:flutter/material.dart';

/// InvoiceFlow Design System — Color Tokens
class AppColors {
  AppColors._();

  // ─── Brand ───────────────────────────────────────────────────────────────
  static const Color accentBlue = Color(0xFF2F5CFF);
  static const Color accentBlueBright = Color(0xFF3A6CFF);
  static const Color accentBlueLight = Color(0x332F5CFF);

  // ─── Dark Theme Background ────────────────────────────────────────────────
  static const Color navyDark = Color(0xFF0B1B3F);
  static const Color navyMid = Color(0xFF0F2047);
  static const Color navyLight = Color(0xFF14224D);
  static const Color navySurface = Color(0xFF1A2D5A);
  static const Color navyCard = Color(0xFF1E3363);

  // ─── Light Theme Background ───────────────────────────────────────────────
  static const Color lightBg = Color(0xFFF5F7FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF0F4FF);
  static const Color lightBorder = Color(0xFFE2E8F5);

  // ─── Semantic ─────────────────────────────────────────────────────────────
  static const Color mintGreen = Color(0xFF2ECC94);
  static const Color mintGreenLight = Color(0x262ECC94);
  static const Color coral = Color(0xFFFF5C7A);
  static const Color coralLight = Color(0x26FF5C7A);
  static const Color amber = Color(0xFFFFAB2E);
  static const Color amberLight = Color(0x26FFAB2E);

  // ─── Status Colors ────────────────────────────────────────────────────────
  static const Color statusPaid = mintGreen;
  static const Color statusPending = amber;
  static const Color statusOverdue = coral;
  static const Color statusDraft = Color(0xFF8B9DC3);
  static const Color statusSent = accentBlue;
  static const Color statusCancelled = Color(0xFF6B7A99);

  // ─── Glass Surfaces ───────────────────────────────────────────────────────
  static const Color glassDark = Color(0x1AFFFFFF);      // 10% white on dark
  static const Color glassLight = Color(0x33FFFFFF);     // 20% white on medium
  static const Color glassBorder = Color(0x33FFFFFF);    // 20% white border
  static const Color glassBorderLight = Color(0x1AFFFFFF); // 10% white border
  static const Color glassHighlight = Color(0x26FFFFFF); // top edge highlight

  // ─── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFD0D9F0);
  static const Color textTertiaryDark = Color(0xFFA0AEC0);
  static const Color textPrimaryLight = Color(0xFF0B1B3F);
  static const Color textSecondaryLight = Color(0xFF4A5680);
  static const Color textTertiaryLight = Color(0xFF8B9DC3);

  // ─── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient navyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyDark, navyLight],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentBlue, accentBlueBright],
  );

  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x26FFFFFF), Color(0x0DFFFFFF)],
  );

  static const LinearGradient mintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2ECC94), Color(0xFF0FA86B)],
  );

  static const LinearGradient coralGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF5C7A), Color(0xFFFF2D55)],
  );
}
