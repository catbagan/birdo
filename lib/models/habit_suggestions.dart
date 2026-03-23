import 'task.dart';

enum SuggestionType { today, daily, weekday }

class HabitSuggestion {
  final String title;
  final TaskCategory category;
  final SuggestionType type;

  const HabitSuggestion(this.title, this.category, this.type);

  /// Returns the RecurrenceRule for this suggestion, or null for one-off
  RecurrenceRule? recurrenceRule(DateTime today) {
    switch (type) {
      case SuggestionType.today:
        return null;
      case SuggestionType.daily:
        return const RecurrenceRule(type: Recurrence.daily);
      case SuggestionType.weekday:
        return RecurrenceRule(
          type: Recurrence.weekly,
          weekDays: [today.weekday],
        );
    }
  }

  /// Human-readable label for the recurrence
  String recurrenceLabel(DateTime today) {
    switch (type) {
      case SuggestionType.today:
        return 'today';
      case SuggestionType.daily:
        return 'daily';
      case SuggestionType.weekday:
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        return 'every ${days[today.weekday - 1]}';
    }
  }
}

/// Fixed set of 4 suggestions: 2 today, 1 daily, 1 weekly — each a different category
const habitSuggestions = [
  HabitSuggestion('Take a shower', TaskCategory.hygiene, SuggestionType.today),
  HabitSuggestion('Take a 20-minute walk', TaskCategory.movement, SuggestionType.today),
  HabitSuggestion('Drink 8 glasses of water', TaskCategory.nutrition, SuggestionType.daily),
  HabitSuggestion('Deep clean the kitchen', TaskCategory.productivity, SuggestionType.weekday),
];
