import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/bird.dart';
import '../theme/theme.dart';

class EnergyBar extends StatelessWidget {
  final Bird bird;
  final bool streakBonusActive;

  const EnergyBar({
    super.key,
    required this.bird,
    this.streakBonusActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final segments = Bird.maxEnergy ~/ Bird.energyPerTask;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bolt_rounded,
                  size: 18,
                  color:
                      bird.energy > 0
                          ? BirdoColors.energy
                          : BirdoColors.textTertiary,
                ),
                const SizedBox(width: BirdoSpacing.xs),
                Text(
                  'Energy',
                  style: GoogleFonts.rubik(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: BirdoColors.textPrimary,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  '${bird.energy}/${Bird.maxEnergy}',
                  style: GoogleFonts.dmSans(
                    color: BirdoColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (streakBonusActive) ...[
                  const SizedBox(width: BirdoSpacing.xs),
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 13,
                    color: BirdoColors.surfaceOrange,
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: BirdoSpacing.sm),
        Row(
          children: List.generate(segments, (index) {
            // Each segment represents energyPerTask units
            final segmentStart = index * Bird.energyPerTask;
            final segmentEnd = segmentStart + Bird.energyPerTask;
            final double fillFraction;
            if (bird.energy >= segmentEnd) {
              fillFraction = 1.0;
            } else if (bird.energy <= segmentStart) {
              fillFraction = 0.0;
            } else {
              fillFraction =
                  (bird.energy - segmentStart) / Bird.energyPerTask;
            }

            final isFilled = fillFraction > 0;
            final fillColor = bird.canGoOnAdventure
                ? BirdoColors.success
                : BirdoColors.energy;

            return Expanded(
              child: Container(
                height: 10,
                margin: EdgeInsets.only(right: index < segments - 1 ? 4 : 0),
                decoration: BoxDecoration(
                  color: BirdoColors.surfaceGray.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: fillFraction,
                  child: Container(
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: isFilled
                          ? [
                              BoxShadow(
                                color: fillColor.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
