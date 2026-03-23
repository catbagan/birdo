import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../models/task.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}, ${d.year}';

void showDebugMenu(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => const DebugMenuContent(),
  );
}

class _DebugColors {
  static const bg = Color(0xFF1A1D23);
  static const surface = Color(0xFF22262E);
  static const surfaceHover = Color(0xFF2A2F38);
  static const border = Color(0xFF333842);
  static const textPrimary = Color(0xFFE2E8F0);
  static const textSecondary = Color(0xFF8892A0);
  static const cyan = Color(0xFF5CC8D4);
  static const orange = Color(0xFFF0A030);
  static const red = Color(0xFFE86060);
  static const green = Color(0xFF5CC88A);
  static const purple = Color(0xFF9B8AE0);
}

class _DebugText {
  static const _base = TextStyle(fontFamilyFallback: ['.SF UI Text', 'Roboto']);

  static final heading = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: _DebugColors.textPrimary,
  );

  static final caption = _base.copyWith(
    fontSize: 11,
    color: _DebugColors.textSecondary,
  );

  static final date = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w600);

  static final sectionLabel = _base.copyWith(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: _DebugColors.textSecondary,
    letterSpacing: 1.5,
  );

  static final button = _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  static final actionLabel = _base.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  static final taskTitle = _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: _DebugColors.textPrimary,
  );

  static final taskMeta = _base.copyWith(
    fontSize: 10,
    color: _DebugColors.textSecondary,
  );
}

class DebugMenuContent extends StatelessWidget {
  const DebugMenuContent({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Consumer<AppState>(
      builder: (context, appState, child) {
        final recurringTasks =
            appState.tasks.where((t) => t.isRecurring).toList();
        final oneOffTasks =
            appState.tasks.where((t) => !t.isRecurring).toList();

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          decoration: const BoxDecoration(
            color: _DebugColors.bg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle + header (fixed)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _DebugColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: _DebugColors.cyan,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('Debug Console', style: _DebugText.heading),
                    const Spacer(),
                    Text(
                      '${oneOffTasks.length} tasks, ${recurringTasks.length} recurring',
                      style: _DebugText.caption,
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: _DebugColors.textSecondary,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Scrollable content
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 16 + bottomPad),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Time travel
                        Text('TIME TRAVEL', style: _DebugText.sectionLabel),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _DebugColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  appState.isTimeTraveling
                                      ? _DebugColors.orange.withValues(
                                        alpha: 0.4,
                                      )
                                      : _DebugColors.border,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (appState.isTimeTraveling) ...[
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: _DebugColors.orange,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Text(
                                    _formatDate(appState.today),
                                    style: _DebugText.date.copyWith(
                                      color:
                                          appState.isTimeTraveling
                                              ? _DebugColors.orange
                                              : _DebugColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _CompactButton(
                                    icon: Icons.chevron_left_rounded,
                                    onTap: () => appState.debugGoBackDay(),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _CompactButton(
                                      label:
                                          appState.isTimeTraveling
                                              ? 'Reset to today'
                                              : 'Today',
                                      enabled: appState.isTimeTraveling,
                                      onTap:
                                          appState.isTimeTraveling
                                              ? () =>
                                                  appState.debugResetToday()
                                              : null,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _CompactButton(
                                    icon: Icons.chevron_right_rounded,
                                    onTap: () => appState.debugAdvanceDay(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Recurring tasks section
                        if (recurringTasks.isNotEmpty) ...[
                          Text(
                            'RECURRING TASKS',
                            style: _DebugText.sectionLabel,
                          ),
                          const SizedBox(height: 8),
                          ...recurringTasks.map((task) =>
                            _RecurringTaskRow(task: task, appState: appState),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Actions
                        Text('ACTIONS', style: _DebugText.sectionLabel),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionButton(
                                icon: Icons.add_task_rounded,
                                label: 'Sample Tasks',
                                color: _DebugColors.green,
                                onTap: () {
                                  appState.debugPopulateSampleTasks();
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ActionButton(
                                icon: Icons.delete_sweep_rounded,
                                label: 'Clear Tasks',
                                color: _DebugColors.red,
                                onTap: () {
                                  appState.debugClearAllTasks();
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _ActionButton(
                          icon: Icons.restart_alt_rounded,
                          label: 'Reset All State',
                          color: _DebugColors.orange,
                          fullWidth: true,
                          onTap: () {
                            appState.debugResetAll();
                          },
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
    );
  }
}

class _RecurringTaskRow extends StatelessWidget {
  final Task task;
  final AppState appState;

  const _RecurringTaskRow({required this.task, required this.appState});

  @override
  Widget build(BuildContext context) {
    final streak = appState.getStreak('${task.id}_${_todayStr(appState)}');
    final rule = task.recurrence!;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _DebugColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _DebugColors.border),
      ),
      child: Row(
        children: [
          // Repeat icon
          Icon(
            Icons.repeat_rounded,
            size: 14,
            color: _DebugColors.purple,
          ),
          const SizedBox(width: 10),
          // Task info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: _DebugText.taskTitle),
                const SizedBox(height: 2),
                Text(
                  '${rule.label}  •  ${task.category.label}  •  since ${_formatDate(task.startDate ?? task.dueDate)}',
                  style: _DebugText.taskMeta,
                ),
              ],
            ),
          ),
          // Streak badge
          if (streak > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _DebugColors.orange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _DebugColors.orange.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    size: 12,
                    color: _DebugColors.orange,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '$streak',
                    style: _DebugText.taskMeta.copyWith(
                      color: _DebugColors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: 6),
          // Delete button
          GestureDetector(
            onTap: () {
              appState.deleteTask(task.id);
            },
            child: const Icon(
              Icons.close_rounded,
              size: 16,
              color: _DebugColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _todayStr(AppState appState) {
    final t = appState.today;
    return DateTime(t.year, t.month, t.day)
        .toIso8601String()
        .substring(0, 10);
  }
}

class _CompactButton extends StatelessWidget {
  final IconData? icon;
  final String? label;
  final VoidCallback? onTap;
  final bool enabled;

  const _CompactButton({
    this.icon,
    this.label,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 36,
        padding: EdgeInsets.symmetric(horizontal: label != null ? 12 : 0),
        decoration: BoxDecoration(
          color: enabled ? _DebugColors.surfaceHover : _DebugColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _DebugColors.border),
        ),
        child: Center(
          child:
              icon != null
                  ? Icon(
                    icon,
                    size: 20,
                    color:
                        enabled
                            ? _DebugColors.textPrimary
                            : _DebugColors.textSecondary.withValues(alpha: 0.4),
                  )
                  : Text(
                    label!,
                    style: _DebugText.button.copyWith(
                      color:
                          enabled
                              ? _DebugColors.textPrimary
                              : _DebugColors.textSecondary.withValues(
                                alpha: 0.4,
                              ),
                    ),
                  ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool fullWidth;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.fullWidth = false,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color:
              _pressed
                  ? widget.color.withValues(alpha: 0.15)
                  : _DebugColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: widget.color.withValues(alpha: _pressed ? 0.5 : 0.25),
          ),
        ),
        child: Row(
          mainAxisAlignment:
              widget.fullWidth
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
          mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Icon(widget.icon, size: 16, color: widget.color),
            const SizedBox(width: 8),
            Text(
              widget.label,
              style: _DebugText.actionLabel.copyWith(color: widget.color),
            ),
          ],
        ),
      ),
    );
  }
}
