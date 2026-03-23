import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../theme/theme.dart';

const _adventureAssets = [
  'assets/celebrate-confetti.svg',
  'assets/holding-trophy-up.svg',
  'assets/surprise-happy.svg',
  'assets/extroverted.svg',
];

void showAdventureResult(BuildContext context, String message) {
  final randomAsset = _adventureAssets[Random().nextInt(_adventureAssets.length)];

  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Adventure Result',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 400),
    transitionBuilder: (context, anim, secondaryAnim, child) {
      return ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
        child: FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: child,
        ),
      );
    },
    pageBuilder: (context, anim, secondaryAnim) {
      return Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.all(BirdoSpacing.xxxl),
            padding: const EdgeInsets.all(BirdoSpacing.xxxl),
            decoration: BoxDecoration(
              color: BirdoColors.surfaceWhite,
              borderRadius: BirdoRadius.xlargeBorder,
              boxShadow: [
                BoxShadow(
                  color: BirdoColors.accent.withValues(alpha: 0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(randomAsset, width: 120, height: 120),
                const SizedBox(height: BirdoSpacing.xxl),
                Text(
                  'Adventure Complete!',
                  style: GoogleFonts.rubik(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: BirdoColors.textPrimary,
                  ),
                ),
                const SizedBox(height: BirdoSpacing.md),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    color: BirdoColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: BirdoSpacing.xxl),
                SizedBox(
                  width: double.infinity,
                  child: BirdoButton(
                    label: 'Awesome!',
                    icon: Icons.celebration_rounded,
                    style: BirdoButtonStyle.energy,
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.read<AppState>().clearAdventureMessage();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
