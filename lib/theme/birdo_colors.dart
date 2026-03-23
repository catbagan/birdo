import 'package:flutter/material.dart';

import '../models/task.dart';

class BirdoColors {
  // -------------------- TEXT COLORS --------------------
  static const Color textPrimary = Color(0xFF1E2A3A);
  static const Color textSecondary = Color(0xFF5A6B7D);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textPlaceholder = Color(0xFFBCC8D6);
  static const Color textWhite = Color(0xFFFCFDFE);
  static const Color textGreen = Color(0xFF3B9B6E);
  static const Color textOrange = Color(0xFFD4851E);

  // -------------------- SURFACE COLORS --------------------
  static const Color surfaceWhite = Color(0xFFFCFDFE);
  static const Color surfaceBackground = Color(0xFFF0F4F9);
  static const Color surfaceCard = Color(0xFFFCFDFE);
  static const Color surfaceGrayLight = Color(0xFFE8EDF3);
  static const Color surfaceGray = Color(0xFFCDD5DE);

  // Primary surface colors
  static const Color surfaceGreen = Color(0xFF4A9BD9);
  static const Color surfaceGreenLight = Color(0xFFE3F0FA);
  static const Color surfaceGreenMuted = Color(0xFFD0E4F5);
  static const Color surfaceBlue = Color(0xFF5A8BAB);
  static const Color surfaceBlueLight = Color(0xFFE4EEF4);
  static const Color surfaceOrange = Color(0xFFE8943A);
  static const Color surfaceOrangeLight = Color(0xFFFFF0DB);

  // Accent
  static const Color accent = Color(0xFF7C6BD4);
  static const Color accentLight = Color(0xFFEDE8FA);

  // Pastel highlights
  static const Color pastelPink = Color(0xFFFCE4EC);
  static const Color pastelPinkDark = Color(0xFFC4506A);
  static const Color pastelMint = Color(0xFFE0F5EE);
  static const Color pastelMintDark = Color(0xFF2E8B63);
  static const Color pastelYellow = Color(0xFFFFF9E6);
  static const Color pastelYellowDark = Color(0xFFA87D1A);
  static const Color pastelBlue = Color(0xFFE3F0FA);
  static const Color pastelBlueDark = Color(0xFF3670B5);

  // -------------------- BORDER COLORS --------------------
  static const Color borderLight = Color(0xFFE1E8F0);
  static const Color borderRegular = Color(0xFFCBD5E1);
  static const Color borderGreenLight = Color(0xFFB0D4EF);

  // -------------------- PRODUCT COLORS --------------------
  static const Color energy = Color(0xFFF0A030);
  static const Color success = Color(0xFF3B9B6E);
  static const Color error = Color(0xFFD04A4A);

  // -------------------- SHADOWS --------------------
  static const Color shadowPrimary = Color(0xFF3580BD);
  static const Color shadowAccent = Color(0xFF7C6BD4);

  // -------------------- CATEGORY COLORS --------------------
  static const Map<TaskCategory, Color> categoryColor = {
    TaskCategory.nutrition: pastelMint,
    TaskCategory.movement: pastelBlue,
    TaskCategory.productivity: pastelYellow,
    TaskCategory.hygiene: pastelPink,
  };

  static const Map<TaskCategory, Color> categoryColorDark = {
    TaskCategory.nutrition: pastelMintDark,
    TaskCategory.movement: pastelBlueDark,
    TaskCategory.productivity: pastelYellowDark,
    TaskCategory.hygiene: pastelPinkDark,
  };
}

class BirdoRadius {
  static const double small = 10.0;
  static const double medium = 14.0;
  static const double large = 20.0;
  static const double xlarge = 28.0;
  static const double pill = 100.0;

  static BorderRadius get smallBorder => BorderRadius.circular(small);
  static BorderRadius get mediumBorder => BorderRadius.circular(medium);
  static BorderRadius get largeBorder => BorderRadius.circular(large);
  static BorderRadius get xlargeBorder => BorderRadius.circular(xlarge);
  static BorderRadius get pillBorder => BorderRadius.circular(pill);
}

class BirdoBorders {
  static const double thin = 1.0;
  static const double regular = 1.5;
  static const double thick = 2.5;
}

class BirdoSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
  static const double huge = 48.0;
}

class BirdoShadows {
  static List<BoxShadow> buttonShadow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.3),
      blurRadius: 0,
      offset: const Offset(3, 3),
    ),
  ];

  static List<BoxShadow> softShadow() => [
    BoxShadow(
      color: const Color(0xFF1E2A3A).withValues(alpha: 0.05),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: const Color(0xFF1E2A3A).withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> cardShadow() => [
    BoxShadow(
      color: const Color(0xFF1E2A3A).withValues(alpha: 0.06),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}
