import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/bird.dart';
import 'models/task.dart';

DateTime _dateOnly(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

String _dateStr(DateTime date) {
  return _dateOnly(date).toIso8601String().substring(0, 10);
}

const String _tasksStorageKey = 'todos';
const String _adventureDateKey = 'adventure_completed_date';
const String _completionsStorageKey = 'recurring_completions';
const String _nudgedTasksStorageKey = 'nudged_task_ids';

class AppState extends ChangeNotifier {
  final List<Task> _tasks = [];
  final Bird _bird = Bird();
  String? _adventureMessage;
  bool _adventureCompleted = false;
  DateTime _selectedDate = _dateOnly(DateTime.now());

  // Recurring task completions: templateId -> set of date strings
  final Map<String, Set<String>> _completions = {};

  // Habit nudge tracking
  String? _lastCompletedOneOffTaskId;
  final Set<String> _nudgedTaskIds = {};

  DateTime? _debugToday;

  DateTime get today => _debugToday ?? _dateOnly(DateTime.now());

  bool get isTimeTraveling => _debugToday != null;

  List<Task> get tasks => List.unmodifiable(_tasks);

  List<Task> get tasksForSelectedDate {
    final date = _selectedDate;
    final ds = _dateStr(date);
    final List<Task> result = [];

    for (final task in _tasks) {
      if (!task.isRecurring) {
        // One-off task: show if dueDate matches
        if (_dateOnly(task.dueDate) == date) {
          result.add(task);
        }
      } else {
        // Recurring template: generate virtual instance if scheduled
        if (task.recurrence!.isScheduledFor(date) &&
            !date.isBefore(_dateOnly(task.startDate ?? task.dueDate))) {
          final isCompleted =
              _completions[task.id]?.contains(ds) ?? false;
          result.add(task.copyWith(
            id: '${task.id}_$ds',
            dueDate: date,
            isCompleted: isCompleted,
          ));
        }
      }
    }
    return result;
  }

  List<Task> get tomorrowTasks {
    final tomorrow = today.add(const Duration(days: 1));
    final List<Task> result = [];
    for (final task in _tasks) {
      if (task.isRecurring) {
        if (task.recurrence!.isScheduledFor(tomorrow) &&
            !tomorrow.isBefore(_dateOnly(task.startDate ?? task.dueDate))) {
          result.add(task.copyWith(dueDate: tomorrow));
        }
      } else if (_dateOnly(task.dueDate) == tomorrow) {
        result.add(task);
      }
    }
    return result;
  }

  Bird get bird => _bird;

  bool get hasStreakBonus {
    final todayDate = today;
    final ds = _dateStr(todayDate);
    for (final task in _tasks) {
      if (task.isRecurring &&
          task.recurrence!.isScheduledFor(todayDate) &&
          !todayDate.isBefore(_dateOnly(task.startDate ?? task.dueDate)) &&
          (_completions[task.id]?.contains(ds) ?? false)) {
        final streak = getStreak('${task.id}_$ds');
        if (streak >= 3) return true;
      }
    }
    return false;
  }
  String? get adventureMessage => _adventureMessage;
  bool get adventureCompleted => _adventureCompleted;
  DateTime get selectedDate => _selectedDate;

  // Habit nudge: returns the one-off task that was just completed (if any)
  Task? get habitNudgeTask {
    if (_lastCompletedOneOffTaskId == null) return null;
    try {
      return _tasks.firstWhere((t) => t.id == _lastCompletedOneOffTaskId);
    } catch (_) {
      _lastCompletedOneOffTaskId = null;
      return null;
    }
  }

  void clearHabitNudge() {
    _lastCompletedOneOffTaskId = null;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = _dateOnly(date);
    notifyListeners();
  }

  void addTask(
    String title, {
    DateTime? dueDate,
    TaskCategory category = TaskCategory.productivity,
    RecurrenceRule? recurrence,
  }) {
    _tasks.add(
      Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        dueDate: dueDate ?? _selectedDate,
        category: category,
        recurrence: recurrence,
        startDate: recurrence != null ? today : null,
      ),
    );
    _saveTasks();
    notifyListeners();
  }

  void completeTask(String id) {
    if (id.contains('_')) {
      // Recurring task virtual instance
      final underscoreIndex = id.indexOf('_');
      final templateId = id.substring(0, underscoreIndex);
      final dateString = id.substring(underscoreIndex + 1);
      _completions.putIfAbsent(templateId, () => {});
      final wasCompleted = _completions[templateId]!.contains(dateString);
      if (wasCompleted) {
        _completions[templateId]!.remove(dateString);
      } else {
        _completions[templateId]!.add(dateString);
      }
      _saveCompletions();
    } else {
      // One-off task
      final task = _tasks.firstWhere((t) => t.id == id);
      task.isCompleted = !task.isCompleted;

      // Trigger habit nudge on first completion of a one-off
      if (task.isCompleted && !_nudgedTaskIds.contains(id)) {
        _lastCompletedOneOffTaskId = id;
        _nudgedTaskIds.add(id);
        _saveNudgedTasks();
      }

      _saveTasks();
    }
    _refreshDayState();
    notifyListeners();
  }

  void deleteTask(String id) {
    if (id.contains('_')) {
      // Deleting a recurring instance → delete the entire template
      final templateId = id.substring(0, id.indexOf('_'));
      _tasks.removeWhere((t) => t.id == templateId);
      _completions.remove(templateId);
      _saveCompletions();
    } else {
      _tasks.removeWhere((t) => t.id == id);
    }
    _saveTasks();
    _refreshDayState();
    notifyListeners();
  }

  void makeTaskRecurring(String taskId, RecurrenceRule rule) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final task = _tasks[index];
    _tasks[index] = task.copyWith(
      recurrence: rule,
      startDate: today,
    );
    // If the one-off was already completed today, record it as a completion
    if (task.isCompleted) {
      final ds = _dateStr(today);
      _completions.putIfAbsent(task.id, () => {});
      _completions[task.id]!.add(ds);
      // Mark as not completed on the template (completions tracked separately)
      _tasks[index] = _tasks[index].copyWith(isCompleted: false);
      _saveCompletions();
    }
    _lastCompletedOneOffTaskId = null;
    _saveTasks();
    _refreshDayState();
    notifyListeners();
  }

  // Streak calculation: count consecutive scheduled completions walking back from today
  int getStreak(String virtualId) {
    String templateId;
    if (virtualId.contains('_')) {
      templateId = virtualId.substring(0, virtualId.indexOf('_'));
    } else {
      return 0; // one-off tasks have no streak
    }

    final template = _tasks.cast<Task?>().firstWhere(
      (t) => t!.id == templateId,
      orElse: () => null,
    );
    if (template == null || !template.isRecurring) return 0;

    final completionDates = _completions[templateId] ?? {};
    int streak = 0;
    DateTime checkDate = today;

    // Walk backward up to 365 days max to avoid infinite loops
    for (int i = 0; i < 365; i++) {
      if (!template.recurrence!.isScheduledFor(checkDate)) {
        checkDate = checkDate.subtract(const Duration(days: 1));
        continue;
      }
      final ds = _dateStr(checkDate);
      if (completionDates.contains(ds)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (_dateOnly(checkDate) == today) {
        // Today is scheduled but not yet completed — don't break streak
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = prefs.getString(_tasksStorageKey);
    if (tasksJson != null) {
      final List<dynamic> decoded = jsonDecode(tasksJson);
      _tasks.clear();
      _tasks.addAll(decoded.map((json) => Task.fromJson(json)));
    }

    // Load recurring completions
    final completionsJson = prefs.getString(_completionsStorageKey);
    if (completionsJson != null) {
      final Map<String, dynamic> decoded = jsonDecode(completionsJson);
      _completions.clear();
      for (final entry in decoded.entries) {
        _completions[entry.key] =
            (entry.value as List<dynamic>).cast<String>().toSet();
      }
    }

    // Load nudged task IDs
    final nudgedJson = prefs.getString(_nudgedTasksStorageKey);
    if (nudgedJson != null) {
      final List<dynamic> decoded = jsonDecode(nudgedJson);
      _nudgedTaskIds.addAll(decoded.cast<String>());
    }

    _refreshDayState();
    await _refreshAdventureState();

    notifyListeners();
  }

  /// Energy is derived from today's completed tasks, with streak bonuses.
  void _refreshDayState() {
    final todayDate = today;
    final ds = _dateStr(todayDate);
    int totalEnergy = 0;

    for (final task in _tasks) {
      if (!task.isRecurring) {
        // One-off task completed today
        if (_dateOnly(task.dueDate) == todayDate && task.isCompleted) {
          totalEnergy += Bird.energyPerTask;
        }
      } else {
        // Recurring task: check if scheduled today and completed
        if (task.recurrence!.isScheduledFor(todayDate) &&
            !todayDate.isBefore(_dateOnly(task.startDate ?? task.dueDate))) {
          if (_completions[task.id]?.contains(ds) ?? false) {
            final virtualId = '${task.id}_$ds';
            final streak = getStreak(virtualId);
            final bonus = streak >= 3 ? 5 : 0;
            totalEnergy += Bird.energyPerTask + bonus;
          }
        }
      }
    }

    _bird.energy = totalEnergy.clamp(0, Bird.maxEnergy);
  }

  Future<void> _refreshAdventureState() async {
    final prefs = await SharedPreferences.getInstance();
    final adventureDateStr = prefs.getString(_adventureDateKey);
    if (adventureDateStr != null) {
      final adventureDate = DateTime.tryParse(adventureDateStr);
      _adventureCompleted =
          adventureDate != null && _dateOnly(adventureDate) == today;
    } else {
      _adventureCompleted = false;
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_tasksStorageKey, tasksJson);
  }

  Future<void> _saveCompletions() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        _completions.map((k, v) => MapEntry(k, v.toList()));
    await prefs.setString(_completionsStorageKey, jsonEncode(encoded));
  }

  Future<void> _saveNudgedTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _nudgedTasksStorageKey,
      jsonEncode(_nudgedTaskIds.toList()),
    );
  }

  Future<void> _saveAdventureDate() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_adventureDateKey, today.toIso8601String());
  }

  Future<void> _clearAdventureDate() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_adventureDateKey);
  }

  void debugSetToday(DateTime date) {
    _debugToday = _dateOnly(date);
    _selectedDate = _debugToday!;
    _refreshDayState();
    _refreshAdventureState().then((_) => notifyListeners());
  }

  void debugResetToday() {
    _debugToday = null;
    _selectedDate = _dateOnly(DateTime.now());
    _refreshDayState();
    _refreshAdventureState().then((_) => notifyListeners());
  }

  void debugAdvanceDay() {
    final current = _debugToday ?? _dateOnly(DateTime.now());
    debugSetToday(current.add(const Duration(days: 1)));
  }

  void debugGoBackDay() {
    final current = _debugToday ?? _dateOnly(DateTime.now());
    debugSetToday(current.subtract(const Duration(days: 1)));
  }

  void debugPopulateSampleTasks() {
    final baseDate = today;
    _tasks.clear();
    _completions.clear();

    // One-off tasks (existing)
    final tasksByDay = {
      -1: [
        ('Journal for 10 minutes', TaskCategory.productivity),
        ('Floss before bed', TaskCategory.hygiene),
      ],
      0: [
        ('Prep a nutritious lunch', TaskCategory.nutrition),
        ('Do a skincare routine', TaskCategory.hygiene),
      ],
      1: [
        ('Deep clean the kitchen', TaskCategory.productivity),
        ('Tidy up your desk', TaskCategory.productivity),
      ],
    };

    var idCounter = 1;
    for (final entry in tasksByDay.entries) {
      final date = baseDate.add(Duration(days: entry.key));
      for (final (title, category) in entry.value) {
        _tasks.add(
          Task(
            id: '${idCounter++}',
            title: title,
            dueDate: date,
            category: category,
          ),
        );
      }
    }

    // Recurring tasks with pre-populated streak histories
    _tasks.add(Task(
      id: 'recurring_water',
      title: 'Drink 8 glasses of water',
      dueDate: baseDate.subtract(const Duration(days: 5)),
      category: TaskCategory.nutrition,
      recurrence: const RecurrenceRule(type: Recurrence.daily),
      startDate: baseDate.subtract(const Duration(days: 5)),
    ));
    // 5-day streak for water
    _completions['recurring_water'] = {};
    for (int i = 5; i >= 1; i--) {
      _completions['recurring_water']!.add(
        _dateStr(baseDate.subtract(Duration(days: i))),
      );
    }

    _tasks.add(Task(
      id: 'recurring_run',
      title: 'Go for a run',
      dueDate: baseDate.subtract(const Duration(days: 7)),
      category: TaskCategory.movement,
      recurrence: const RecurrenceRule(
        type: Recurrence.weekly,
        weekDays: [1, 2, 3, 4, 5],
      ),
      startDate: baseDate.subtract(const Duration(days: 7)),
    ));
    // 3-day streak for running (weekdays only)
    _completions['recurring_run'] = {};
    int weekdaysAdded = 0;
    for (int i = 1; weekdaysAdded < 3; i++) {
      final d = baseDate.subtract(Duration(days: i));
      if (d.weekday <= 5) {
        _completions['recurring_run']!.add(_dateStr(d));
        weekdaysAdded++;
      }
    }

    _tasks.add(Task(
      id: 'recurring_read',
      title: 'Read for 30 minutes',
      dueDate: baseDate.subtract(const Duration(days: 3)),
      category: TaskCategory.productivity,
      recurrence: const RecurrenceRule(type: Recurrence.daily),
      startDate: baseDate.subtract(const Duration(days: 3)),
    ));
    // No completions yet — fresh habit

    _saveTasks();
    _saveCompletions();
    _refreshDayState();
    notifyListeners();
  }

  void debugResetAll() {
    _tasks.clear();
    _completions.clear();
    _nudgedTaskIds.clear();
    _lastCompletedOneOffTaskId = null;
    _bird.resetEnergy();
    _adventureCompleted = false;
    _adventureMessage = null;
    _debugToday = null;
    _selectedDate = _dateOnly(DateTime.now());
    _saveTasks();
    _saveCompletions();
    _saveNudgedTasks();
    _clearAdventureDate();
    notifyListeners();
  }

  void debugClearAllTasks() {
    _tasks.clear();
    _completions.clear();
    _saveTasks();
    _saveCompletions();
    _refreshDayState();
    notifyListeners();
  }

  Future<void> startAdventure() async {
    if (!_bird.canGoOnAdventure) return;

    _bird.isOnAdventure = true;
    _adventureMessage = null;
    notifyListeners();

    // Simulate adventure duration
    await Future.delayed(const Duration(seconds: 3));

    _bird.isOnAdventure = false;
    _adventureCompleted = true;
    _adventureMessage = _getStreakAwareAdventureMessage();
    _saveAdventureDate();
    notifyListeners();
  }

  void clearAdventureMessage() {
    _adventureMessage = null;
    notifyListeners();
  }

  String _getStreakAwareAdventureMessage() {
    final todayDate = today;
    final ds = _dateStr(todayDate);

    // Gather completed tasks and their categories
    final completedCategories = <TaskCategory>[];
    int maxStreak = 0;

    for (final task in _tasks) {
      if (!task.isRecurring) {
        if (_dateOnly(task.dueDate) == todayDate && task.isCompleted) {
          completedCategories.add(task.category);
        }
      } else {
        if (task.recurrence!.isScheduledFor(todayDate) &&
            (_completions[task.id]?.contains(ds) ?? false)) {
          completedCategories.add(task.category);
          final streak = getStreak('${task.id}_$ds');
          if (streak > maxStreak) maxStreak = streak;
        }
      }
    }

    // Category-themed message pools
    const categoryMessages = <TaskCategory, List<String>>{
      TaskCategory.movement: [
        "Birdo went mountain hiking and found a summit view!",
        "Birdo raced through a canyon and set a new personal best!",
        "Birdo explored a forest trail and discovered a hidden waterfall!",
      ],
      TaskCategory.nutrition: [
        "Birdo discovered a hidden garden full of berries!",
        "Birdo shared a feast with forest friends!",
        "Birdo found a sunny orchard and picked fresh fruit!",
      ],
      TaskCategory.productivity: [
        "Birdo built an impressive nest in record time!",
        "Birdo organized the forest library by dewdrop number!",
        "Birdo helped fellow birds plan their migration route!",
      ],
      TaskCategory.hygiene: [
        "Birdo found a sparkling waterfall and took a refreshing bath!",
        "Birdo preened its feathers until they gleamed in the sun!",
        "Birdo discovered a warm hot spring in the mountains!",
      ],
    };

    // Pick the most-represented category
    TaskCategory topCategory = TaskCategory.productivity;
    if (completedCategories.isNotEmpty) {
      final counts = <TaskCategory, int>{};
      for (final c in completedCategories) {
        counts[c] = (counts[c] ?? 0) + 1;
      }
      topCategory = counts.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
    }

    final messages = categoryMessages[topCategory]!;
    final message = messages[DateTime.now().millisecond % messages.length];

    // Streak suffix
    String streakSuffix = '';
    if (maxStreak >= 7) {
      streakSuffix = ' Your consistency is legendary!';
    } else if (maxStreak >= 3) {
      streakSuffix = ' Your streak energy powered an extra adventure!';
    }

    return '$message$streakSuffix';
  }
}
