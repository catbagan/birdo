import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task.dart';
import '../theme/theme.dart';

class HabitNudge extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const HabitNudge({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: BirdoSpacing.xl),
        padding: const EdgeInsets.symmetric(
          horizontal: BirdoSpacing.md,
          vertical: BirdoSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: BirdoColors.accentLight,
          borderRadius: BirdoRadius.largeBorder,
          border: Border.all(
            color: BirdoColors.accent.withValues(alpha: 0.25),
            width: BirdoBorders.thin,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: BirdoColors.accent,
            ),
            const SizedBox(width: BirdoSpacing.sm),
            Expanded(
              child: Text(
                'Make "${task.title}" a habit?',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: BirdoColors.accent,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: BirdoColors.accent.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
