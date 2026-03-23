import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../models/task.dart';
import '../theme/theme.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/adventure_dialog.dart';
import '../widgets/bird_widget.dart';
import '../widgets/debug_menu.dart';
import '../widgets/habit_nudge.dart';
import '../widgets/task_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (appState.adventureMessage != null) {
              showAdventureResult(context, appState.adventureMessage!);
            }
          });

          final allTasks = appState.tasksForSelectedDate;
          final incompleteTasks =
              allTasks.where((t) => !t.isCompleted).toList();
          final allDone =
              allTasks.isNotEmpty && incompleteTasks.isEmpty;
          final bestStreak = allDone
              ? allTasks
                  .map((t) => appState.getStreak(t.id))
                  .fold(0, (a, b) => a > b ? a : b)
              : 0;

          return SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    BirdoSpacing.xxl,
                    BirdoSpacing.lg,
                    BirdoSpacing.xxl,
                    0,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Birdo Tasks',
                              style: GoogleFonts.rubik(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: BirdoColors.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              _getGreeting(),
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: BirdoColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (allTasks.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: BirdoSpacing.md,
                            vertical: BirdoSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: BirdoColors.accentLight,
                            borderRadius: BirdoRadius.pillBorder,
                            border: Border.all(
                              color:
                                  BirdoColors.accent.withValues(alpha: 0.2),
                              width: BirdoBorders.thin,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.task_alt_rounded,
                                size: 14,
                                color: BirdoColors.accent,
                              ),
                              const SizedBox(width: BirdoSpacing.xs),
                              Text(
                                '${allTasks.where((t) => t.isCompleted).length}'
                                '/'
                                '${allTasks.length}',
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: BirdoColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BirdoSpacing.xl,
                  ),
                  child: BirdWidget(
                    bird: appState.bird,
                    onAdventureTap: () => appState.startAdventure(),
                    adventureCompleted: appState.adventureCompleted,
                    streakBonusActive: appState.hasStreakBonus,
                    speechBubble: _birdSpeech(appState, allTasks, allDone),
                  ),
                ),
                const SizedBox(height: BirdoSpacing.md),
                if (!allDone) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: BirdoSpacing.xl,
                    ),
                    child: Text(
                      incompleteTasks.isNotEmpty
                          ? 'Today\'s Tasks'
                          : allTasks.isEmpty
                              ? 'No tasks yet!'
                              : '',
                      style: GoogleFonts.rubik(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: BirdoColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: BirdoSpacing.sm),
                ],
                Expanded(
                  child: TaskList(
                    tasks: incompleteTasks,
                    onComplete: appState.completeTask,
                    onDelete: appState.deleteTask,
                    getStreak: appState.getStreak,
                    allCompleted: allDone,
                    bestStreak: bestStreak,
                    onAddHabit: (suggestion) {
                      appState.addTask(
                        suggestion.title,
                        category: suggestion.category,
                        recurrence: suggestion.recurrenceRule(appState.today),
                      );
                    },
                    tomorrowTasks: appState.tomorrowTasks,
                    today: appState.today,
                  ),
                ),
                // Habit nudge
                if (appState.habitNudgeTask != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: BirdoSpacing.sm,
                    ),
                    child: Dismissible(
                      key: Key('nudge_${appState.habitNudgeTask!.id}'),
                      direction: DismissDirection.horizontal,
                      onDismissed: (_) => appState.clearHabitNudge(),
                      child: HabitNudge(
                        task: appState.habitNudgeTask!,
                        onTap: () async {
                          final nudgeTask = appState.habitNudgeTask!;
                          appState.clearHabitNudge();
                          final result = await showAddTaskDialog(
                            context,
                            initialTitle: nudgeTask.title,
                            initialCategory: nudgeTask.category,
                            showRecurrence: true,
                          );
                          if (result != null && result.recurrence != null) {
                            // Convert in-place to preserve ID and today's completion
                            appState.makeTaskRecurring(
                              nudgeTask.id,
                              result.recurrence!,
                            );
                          }
                        },
                        onDismiss: () => appState.clearHabitNudge(),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BirdoSpacing.xl,
                    vertical: BirdoSpacing.sm,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: BirdoButton(
                      label: 'Add Task',
                      icon: Icons.add_rounded,
                      onPressed: () async {
                        final result = await showAddTaskDialog(context);
                        if (result != null) {
                          appState.addTask(
                            result.title,
                            category: result.category,
                            recurrence: result.recurrence,
                          );
                        }
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    bottom:
                        MediaQuery.of(context).padding.bottom > 0
                            ? MediaQuery.of(context).padding.bottom - 4
                            : BirdoSpacing.xs,
                    top: BirdoSpacing.xs,
                  ),
                  child: GestureDetector(
                    onTap: () => showDebugMenu(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: BirdoSpacing.md,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color:
                            appState.isTimeTraveling
                                ? BirdoColors.surfaceOrangeLight
                                : BirdoColors.surfaceGray,
                        borderRadius: BirdoRadius.pillBorder,
                        border: Border.all(
                          color:
                              appState.isTimeTraveling
                                  ? BirdoColors.surfaceOrange.withValues(
                                    alpha: 0.3,
                                  )
                                  : BirdoColors.borderRegular,
                          width: BirdoBorders.thin,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            appState.isTimeTraveling
                                ? Icons.history_rounded
                                : Icons.bug_report_outlined,
                            size: 13,
                            color:
                                appState.isTimeTraveling
                                    ? BirdoColors.textOrange
                                    : BirdoColors.textPrimary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Debug',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color:
                                  appState.isTimeTraveling
                                      ? BirdoColors.textOrange
                                      : BirdoColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String? _birdSpeech(AppState appState, List<Task> todayTasks, bool allDone) {
    if (appState.bird.isOnAdventure) return null;
    if (allDone) {
      return 'Great work today. You earned it!';
    }
    if (todayTasks.isEmpty) {
      return 'Consider adding a habit to send me on adventures!';
    }
    if (todayTasks.isNotEmpty) {
      return 'Nice progress so far. Keep it up!';
    }
    return null;
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning! Ready to be productive?';
    if (hour < 17) return 'Good afternoon! Keep it going.';
    return 'Good evening! Wrapping up the day?';
  }
}
