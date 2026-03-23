import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task.dart';
import '../theme/theme.dart';

class AddTaskResult {
  final String title;
  final TaskCategory category;
  final RecurrenceRule? recurrence;

  const AddTaskResult({
    required this.title,
    required this.category,
    this.recurrence,
  });
}

Future<AddTaskResult?> showAddTaskDialog(
  BuildContext context, {
  String? initialTitle,
  TaskCategory? initialCategory,
  bool showRecurrence = false,
}) {
  return showDialog<AddTaskResult>(
    context: context,
    builder: (context) => _AddTaskDialog(
      initialTitle: initialTitle,
      initialCategory: initialCategory,
      showRecurrence: showRecurrence,
    ),
  );
}

class _AddTaskDialog extends StatefulWidget {
  final String? initialTitle;
  final TaskCategory? initialCategory;
  final bool showRecurrence;

  const _AddTaskDialog({
    this.initialTitle,
    this.initialCategory,
    this.showRecurrence = false,
  });

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _controller;
  late TaskCategory _selectedCategory;
  Recurrence _selectedRecurrence = Recurrence.none;
  late bool _showRecurrenceOptions;
  final Set<int> _selectedWeekDays = {};

  // Highlight animation for recurrence section
  late final AnimationController _highlightController;
  late final Animation<double> _highlightAnim;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle ?? '');
    _selectedCategory = widget.initialCategory ?? TaskCategory.productivity;
    _showRecurrenceOptions = widget.showRecurrence;

    _highlightController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _highlightAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 2),
    ]).animate(CurvedAnimation(
      parent: _highlightController,
      curve: Curves.easeOut,
    ));

    if (widget.showRecurrence) {
      // Start pulse after dialog finishes opening
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _highlightController.forward();
      });
    }
  }

  String get _recurrenceLabel {
    switch (_selectedRecurrence) {
      case Recurrence.none:
        return 'Does not repeat';
      case Recurrence.daily:
        return 'Every day';
      case Recurrence.weekdays:
        return 'Every weekday';
      case Recurrence.weekly:
        if (_selectedWeekDays.isEmpty) return 'Weekly...';
        const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final days =
            (_selectedWeekDays.toList()..sort()).map((d) => names[d - 1]);
        return 'Every ${days.join(', ')}';
    }
  }

  bool get _canSubmit {
    if (_selectedRecurrence == Recurrence.weekly && _selectedWeekDays.isEmpty) {
      return false;
    }
    return true;
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty && _canSubmit) {
      RecurrenceRule? rule;
      if (_selectedRecurrence != Recurrence.none) {
        rule = RecurrenceRule(
          type: _selectedRecurrence,
          weekDays: _selectedRecurrence == Recurrence.weekly
              ? (_selectedWeekDays.toList()..sort())
              : const [],
        );
      }
      Navigator.pop(
        context,
        AddTaskResult(
          title: text,
          category: _selectedCategory,
          recurrence: rule,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _highlightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: BirdoColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BirdoRadius.xlargeBorder,
      ),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: BirdoSpacing.xxl,
        vertical: BirdoSpacing.xxl,
      ),
      child: Padding(
        padding: const EdgeInsets.all(BirdoSpacing.xxl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'New Task',
                      style: GoogleFonts.rubik(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: BirdoColors.textPrimary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: BirdoColors.surfaceGrayLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: BirdoColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BirdoSpacing.md),

              // Title input
              BirdoTextField(
                controller: _controller,
                hintText: 'What needs doing?',
                autofocus: true,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: BirdoSpacing.md),

              // Category
              Text(
                'Category',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: BirdoColors.textSecondary,
                ),
              ),
              const SizedBox(height: BirdoSpacing.sm),
              Column(
                spacing: BirdoSpacing.sm,
                children: TaskCategory.values.map((category) {
                  final isSelected = _selectedCategory == category;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedCategory = category),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: BirdoSpacing.md,
                        vertical: BirdoSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? BirdoColors.categoryColor[category]
                            : BirdoColors.surfaceGrayLight,
                        borderRadius: BirdoRadius.pillBorder,
                        border: Border.all(
                          color: isSelected
                              ? BirdoColors.categoryColorDark[category]!
                              : BirdoColors.borderLight,
                          width: BirdoBorders.regular,
                        ),
                      ),
                      child: Text(
                        category.label,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? BirdoColors.categoryColorDark[category]!
                              : BirdoColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: BirdoSpacing.md),

              // Repeat — collapsed by default, tappable to expand
              AnimatedBuilder(
                animation: _highlightAnim,
                builder: (context, child) {
                  return GestureDetector(
                    onTap: () => setState(() {
                      _showRecurrenceOptions = !_showRecurrenceOptions;
                    }),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: BirdoSpacing.md,
                        vertical: BirdoSpacing.sm + 2,
                      ),
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          _selectedRecurrence != Recurrence.none
                              ? BirdoColors.accentLight
                              : BirdoColors.surfaceGrayLight,
                          BirdoColors.accent.withValues(alpha: 0.2),
                          _highlightAnim.value,
                        ),
                        borderRadius: BirdoRadius.pillBorder,
                        border: Border.all(
                          color: Color.lerp(
                            _selectedRecurrence != Recurrence.none
                                ? BirdoColors.accent.withValues(alpha: 0.4)
                                : BirdoColors.borderLight,
                            BirdoColors.accent,
                            _highlightAnim.value,
                          )!,
                          width: BirdoBorders.regular,
                        ),
                      ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.repeat_rounded,
                        size: 16,
                        color: _selectedRecurrence != Recurrence.none
                            ? BirdoColors.accent
                            : BirdoColors.textTertiary,
                      ),
                      const SizedBox(width: BirdoSpacing.sm),
                      Expanded(
                        child: Text(
                          _recurrenceLabel,
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _selectedRecurrence != Recurrence.none
                                ? BirdoColors.accent
                                : BirdoColors.textSecondary,
                          ),
                        ),
                      ),
                      Icon(
                        _showRecurrenceOptions
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: 18,
                        color: BirdoColors.textTertiary,
                      ),
                    ],
                  ),
                    ),
                  );
                },
              ),

              // Expanded recurrence options
              if (_showRecurrenceOptions) ...[
                const SizedBox(height: BirdoSpacing.sm),
                _buildRecurrenceChips(),
                if (_selectedRecurrence == Recurrence.weekly) ...[
                  const SizedBox(height: BirdoSpacing.sm),
                  _buildWeekDayPicker(),
                ],
              ],

              const SizedBox(height: BirdoSpacing.lg),

              // Submit
              SizedBox(
                width: double.infinity,
                child: BirdoButton(
                  label: 'Add Task',
                  icon: Icons.add_rounded,
                  onPressed: _canSubmit ? _submit : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecurrenceChips() {
    final options = [
      (Recurrence.none, 'None'),
      (Recurrence.daily, 'Daily'),
      (Recurrence.weekly, 'Weekly'),
    ];

    return Row(
      spacing: BirdoSpacing.sm,
      children: options.map((option) {
        final (recurrence, label) = option;
        final isSelected = _selectedRecurrence == recurrence;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() {
              _selectedRecurrence = recurrence;
              if (recurrence != Recurrence.weekly) {
                _selectedWeekDays.clear();
              }
              if (recurrence == Recurrence.none) {
                _showRecurrenceOptions = false;
              }
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: BirdoSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? BirdoColors.accentLight
                    : BirdoColors.surfaceGrayLight,
                borderRadius: BirdoRadius.pillBorder,
                border: Border.all(
                  color: isSelected
                      ? BirdoColors.accent.withValues(alpha: 0.4)
                      : BirdoColors.borderLight,
                  width: BirdoBorders.regular,
                ),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? BirdoColors.accent
                      : BirdoColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeekDayPicker() {
    const dayLabels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final weekDay = index + 1;
        final isSelected = _selectedWeekDays.contains(weekDay);
        return GestureDetector(
          onTap: () => setState(() {
            if (isSelected) {
              _selectedWeekDays.remove(weekDay);
            } else {
              _selectedWeekDays.add(weekDay);
            }
          }),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isSelected
                  ? BirdoColors.accent
                  : BirdoColors.surfaceGrayLight,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? BirdoColors.accent
                    : BirdoColors.borderLight,
                width: BirdoBorders.regular,
              ),
            ),
            child: Center(
              child: Text(
                dayLabels[index],
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? BirdoColors.textWhite
                      : BirdoColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
