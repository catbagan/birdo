enum TaskCategory {
  nutrition,
  movement,
  productivity,
  hygiene;

  String get label {
    return name[0].toUpperCase() + name.substring(1);
  }
}

enum Recurrence { none, daily, weekdays, weekly }

class RecurrenceRule {
  final Recurrence type;
  final List<int> weekDays; // 1=Mon..7=Sun (DateTime.monday..sunday)

  const RecurrenceRule({
    this.type = Recurrence.none,
    this.weekDays = const [],
  });

  bool isScheduledFor(DateTime date) {
    switch (type) {
      case Recurrence.none:
        return false;
      case Recurrence.daily:
        return true;
      case Recurrence.weekdays:
        return date.weekday <= 5;
      case Recurrence.weekly:
        return weekDays.contains(date.weekday);
    }
  }

  String get label {
    switch (type) {
      case Recurrence.none:
        return 'Does not repeat';
      case Recurrence.daily:
        return 'Every day';
      case Recurrence.weekdays:
        return 'Every weekday';
      case Recurrence.weekly:
        final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final days =
            weekDays.map((d) => dayNames[d - 1]).join(', ');
        return 'Weekly on $days';
    }
  }

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'weekDays': weekDays,
  };

  factory RecurrenceRule.fromJson(Map<String, dynamic> json) => RecurrenceRule(
    type: Recurrence.values.byName(json['type'] as String),
    weekDays: (json['weekDays'] as List<dynamic>).cast<int>(),
  );
}

class Task {
  final String id;
  final String title;
  final DateTime dueDate;
  final TaskCategory category;
  final RecurrenceRule? recurrence;
  final DateTime? startDate;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.category,
    this.recurrence,
    this.startDate,
    this.isCompleted = false,
  });

  bool get isRecurring =>
      recurrence != null && recurrence!.type != Recurrence.none;

  Task copyWith({
    String? id,
    String? title,
    DateTime? dueDate,
    TaskCategory? category,
    RecurrenceRule? recurrence,
    DateTime? startDate,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      recurrence: recurrence ?? this.recurrence,
      startDate: startDate ?? this.startDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'dueDate': dueDate.toIso8601String(),
      'category': category.name,
      'isCompleted': isCompleted,
      if (recurrence != null) 'recurrence': recurrence!.toJson(),
      if (startDate != null) 'startDate': startDate!.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      category: TaskCategory.values.byName(
        json['category'] as String? ?? 'productivity',
      ),
      isCompleted: json['isCompleted'] as bool? ?? false,
      recurrence: json['recurrence'] != null
          ? RecurrenceRule.fromJson(json['recurrence'] as Map<String, dynamic>)
          : null,
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : null,
    );
  }
}
