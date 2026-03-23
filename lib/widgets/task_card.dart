import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task.dart';
import '../theme/theme.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final Function(String) onComplete;
  final bool isRecurring;
  final int streakCount;

  const TaskCard({
    super.key,
    required this.task,
    required this.onComplete,
    this.isRecurring = false,
    this.streakCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BirdoColors.surfaceCard,
        borderRadius: BirdoRadius.largeBorder,
        border: Border.all(
          color: BirdoColors.borderLight,
          width: BirdoBorders.thin,
        ),
        boxShadow: BirdoShadows.softShadow(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BirdoSpacing.lg,
          vertical: BirdoSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: BirdoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        task.category.label,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: BirdoColors.categoryColorDark[task.category],
                        ),
                      ),
                      if (isRecurring) ...[
                        const SizedBox(width: BirdoSpacing.sm),
                        Icon(
                          Icons.repeat_rounded,
                          size: 12,
                          color: BirdoColors.textTertiary,
                        ),
                        if (streakCount > 0) ...[
                          const SizedBox(width: BirdoSpacing.xs),
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 13,
                            color: streakCount >= 7
                                ? BirdoColors.energy
                                : BirdoColors.surfaceOrange,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '$streakCount',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: streakCount >= 7
                                  ? BirdoColors.energy
                                  : BirdoColors.surfaceOrange,
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: BirdoSpacing.sm),
            BirdoIconButton(
              icon: Icons.check_rounded,
              onPressed: () => onComplete(task.id),
              color: BirdoColors.success,
              size: 36,
            ),
          ],
        ),
      ),
    );
  }
}
