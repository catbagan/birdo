import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit_suggestions.dart';
import '../models/task.dart';
import '../theme/theme.dart';
import 'task_card.dart';
import 'tomorrow_preview.dart';

class TaskList extends StatelessWidget {
  final List<Task> tasks;
  final Function(String) onComplete;
  final Function(String) onDelete;
  final int Function(String)? getStreak;
  final bool allCompleted;
  final int bestStreak;
  final void Function(HabitSuggestion)? onAddHabit;
  final List<Task> tomorrowTasks;
  final DateTime? today;

  const TaskList({
    super.key,
    required this.tasks,
    required this.onComplete,
    required this.onDelete,
    this.getStreak,
    this.allCompleted = false,
    this.bestStreak = 0,
    this.onAddHabit,
    this.tomorrowTasks = const [],
    this.today,
  });

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: BirdoSpacing.xl,
          vertical: allCompleted ? BirdoSpacing.md : BirdoSpacing.lg,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (allCompleted) ...[
              SvgPicture.asset(
                'assets/celebrate-confetti.svg',
                width: 60,
                height: 60,
              ),
              const SizedBox(height: BirdoSpacing.sm),
              Text(
                'All done!',
                style: GoogleFonts.rubik(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: BirdoColors.textPrimary,
                ),
              ),
              const SizedBox(height: BirdoSpacing.xs),
              Text(
                _completedMessage(),
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  color: BirdoColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ] else ...[
              Text(
                'Complete tasks to give Birdo energy\nand send it on an adventure.',
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  color: BirdoColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
            if (onAddHabit != null) ...[
              const SizedBox(height: BirdoSpacing.md),
              ..._getSuggestions().map((s) => Padding(
                padding: const EdgeInsets.only(bottom: BirdoSpacing.xs),
                child: _SuggestionChip(
                  suggestion: s,
                  onTap: () => onAddHabit!(s),
                  today: today ?? DateTime.now(),
                ),
              )),
            ],
            if (allCompleted && tomorrowTasks.isNotEmpty) ...[
              const SizedBox(height: BirdoSpacing.md),
              TomorrowPreview(tasks: tomorrowTasks),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: BirdoSpacing.xl),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: BirdoSpacing.sm),
          child: Dismissible(
            key: Key(task.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => onDelete(task.id),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: BirdoSpacing.xxl),
              decoration: BoxDecoration(
                color: BirdoColors.error,
                borderRadius: BirdoRadius.largeBorder,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: BirdoColors.textWhite,
              ),
            ),
            child: TaskCard(
              task: task,
              onComplete: onComplete,
              isRecurring: task.isRecurring,
              streakCount: getStreak != null ? getStreak!(task.id) : 0,
            ),
          ),
        );
      },
    );
  }

  List<HabitSuggestion> _getSuggestions() {
    if (allCompleted) return habitSuggestions.take(2).toList();
    return habitSuggestions;
  }

  String _completedMessage() {
    if (bestStreak >= 7) {
      return '$bestStreak-day streak! Birdo is thriving thanks to you.';
    } else if (bestStreak >= 3) {
      return '$bestStreak-day streak and counting! Keep it up.';
    }
    return 'Great job completing all your tasks today.';
  }
}

class _SuggestionChip extends StatelessWidget {
  final HabitSuggestion suggestion;
  final VoidCallback onTap;
  final DateTime today;

  const _SuggestionChip({
    required this.suggestion,
    required this.onTap,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final darkColor = BirdoColors.categoryColorDark[suggestion.category]!;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: BirdoSpacing.md,
          vertical: BirdoSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: BirdoColors.categoryColor[suggestion.category],
          borderRadius: BirdoRadius.pillBorder,
          border: Border.all(
            color: darkColor.withValues(alpha: 0.3),
            width: BirdoBorders.thin,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.add_rounded,
              size: 16,
              color: darkColor,
            ),
            const SizedBox(width: BirdoSpacing.sm),
            Expanded(
              child: Text(
                suggestion.title,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: darkColor,
                ),
              ),
            ),
            Text(
              suggestion.recurrenceLabel(today),
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: darkColor.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
