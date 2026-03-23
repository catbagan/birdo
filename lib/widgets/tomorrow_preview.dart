import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task.dart';
import '../theme/theme.dart';

class TomorrowPreview extends StatelessWidget {
  final List<Task> tasks;

  const TomorrowPreview({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: BirdoSpacing.xl),
      padding: const EdgeInsets.symmetric(
        horizontal: BirdoSpacing.md,
        vertical: BirdoSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: BirdoColors.surfaceGreenLight,
        borderRadius: BirdoRadius.largeBorder,
        border: Border.all(
          color: BirdoColors.borderGreenLight.withValues(alpha: 0.5),
          width: BirdoBorders.thin,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.upcoming_rounded,
                size: 16,
                color: BirdoColors.textGreen,
              ),
              const SizedBox(width: BirdoSpacing.xs),
              Text(
                'Coming up tomorrow',
                style: GoogleFonts.rubik(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: BirdoColors.textGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: BirdoSpacing.sm),
          ...tasks.map((task) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: BirdoColors.categoryColorDark[task.category],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: BirdoSpacing.sm),
                Expanded(
                  child: Text(
                    task.title,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: BirdoColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
