# Birdo Tasks

A gamified Flutter task app with a bird companion. Complete tasks to charge your bird's energy and send it on adventures.

## Prerequisites

### Install Flutter

1. **Download Flutter SDK** from [flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install) and follow the instructions for your OS (macOS, Windows, or Linux).

2. **Add Flutter to your PATH** so you can run `flutter` from any terminal. The installer will guide you through this, or you can add it manually.

3. **Run the Flutter doctor** to verify your installation and check for any missing dependencies:
   ```bash
   flutter doctor
   ```
   You only need the **Flutter** and **Chrome** checks to pass for this project (web target). You can ignore Android/iOS toolchain warnings if you plan to run in Chrome.

4. **Enable web support** (should be on by default in recent Flutter versions):
   ```bash
   flutter config --enable-web
   ```

## Getting Started

```bash
flutter pub get
flutter run -d chrome   # Web (We recommend using this)
flutter run             # Native (iOS/Android/macOS)
```

## How to approach this exercise:

- **Use whatever tools you normally use**, including LLM coding assistants (Copilot, Cursor, Claude Code, ChatGPT, etc.). We want to see how you actually work.
- **Target 4–6 hours.** We value speed and want to see how much you can accomplish in a tight time constraint.
- **You should have high comprehension of your code.** Be prepared to explain any part of your solution, why you made the choices you did, and how things work under the hood.
- **Don't know Flutter? That's okay.** We work with Flutter, but we tried to make this codebase as straightforward as possible. If you have any questions or trouble, feel free to reach out. Part of what we're testing is that you are comfortable diving in to an unfamiliar technology.

## Your Task

### Part 1: Recurring Tasks

Add support for **recurring tasks** — tasks that repeat on a schedule (e.g. daily, weekly, monthly).

A user should be able to:
1. Create a task that recurs on a schedule (e.g. "Meditate" every day, "Groceries" every week)
2. See recurring task instances appear on the appropriate dates
3. Complete a recurring instance on one date without affecting other dates

As you think about how to add recurrence, consider what features you  may want to build in the future for a habit-building app. This might inform your approach. There are several ways to solve this, but some have more downsides than others.

Use the **Debug Menu** (bottom of the screen) to time-travel between dates and verify your recurrence logic works correctly. Note that time-travel wouldn't be a user facing feature, it's just there for you to easily dev and debug.

### Part 2: Habit Promotion

Recurring tasks are a natural fit for building habits. Design and implement a feature that **helps users stay motivated with their recurring tasks**. This is intentionally open-ended — we want to see your product thinking.

Some questions to consider (you don't need to address all of these):
- How might the app encourage consistency over time?
- How could the bird/energy system tie into habit streaks or progress?
- What would make a user *want* to come back and complete their recurring tasks?

Keep the scope reasonable — a focused, well-executed idea is better than several half-finished ones.

### Where to start

The main files you'll work with:

| File | What's there |
|------|-------------|
| `lib/models/task.dart` | Task data model |
| `lib/app_state.dart` | State management |
| `lib/screens/home_screen.dart` | Main screen |
| `lib/widgets/add_task_dialog.dart` | "Add Task" dialog — you'll likely extend this for recurrence options |

You're free to modify any file, add new files, or restructure as you see fit.

### Things to keep in mind

- **Persistence**: Tasks are saved as JSON via SharedPreferences. Your recurrence fields need to serialize/deserialize.
- **Date handling**: Use `appState.today` (not `DateTime.now()`) for date logic — this respects the debug time-travel feature.
- **Design**: The app has a rough design system in `lib/theme/`. 

---

## Architecture

### State Management
- **Provider** with a single `AppState` (`ChangeNotifier`)
- Access state via `context.read<AppState>()` or `Consumer<AppState>` for reactive rebuilds

### Persistence
- **SharedPreferences** with JSON serialization
- Auto-saves on every mutation, auto-loads on startup
- We chose SharedPreferences for simplicity. All tasks are loaded into memory at startup and "queried" via normal Dart list operations (`.where()`, `.fold()`, etc.). If you need to persist new data, follow the existing pattern in `AppState` — add a storage key, serialize with `jsonEncode`/`jsonDecode`, and save on mutation. You're welcome to introduce a more robust datastore (SQLite, Hive, etc.) if you feel it's warranted, but we'd recommend optimizing for speed over infrastructure.

### Project Structure

```
lib/
├── main.dart                 // App entry, Provider setup, theme config
├── app_state.dart            // All app state and business logic
├── models/
│   ├── task.dart             // Task model with JSON serialization
│   └── bird.dart             // Bird companion (energy system)
├── screens/
│   └── home_screen.dart      // Main screen layout
├── theme/
│   ├── theme.dart            // Barrel file for theme
│   ├── birdo_colors.dart     // Colors, spacing, radius, shadows
│   ├── birdo_card.dart       // Card, TextField, Checkbox components
│   └── birdo_button.dart     // Button components (primary/secondary/energy)
└── widgets/
    ├── bird_widget.dart      // Bird display, energy bar, adventure button
    ├── task_list.dart        // Task list with swipe-to-delete
    ├── task_card.dart        // Individual task card with complete button
    ├── add_task_dialog.dart  // Dialog for adding new tasks
    └── debug_menu.dart       // Time travel, sample data, reset
```

## AppState API

```dart
// Getters
appState.tasks                  // All tasks (unfiltered)
appState.tasksForSelectedDate   // Tasks for the currently selected date
appState.selectedDate           // Currently viewed date
appState.today                  // Effective "today" (respects debug time travel)
appState.bird                   // Bird state (energy, isOnAdventure)

// Actions
appState.addTask(title, {dueDate, category})  // Add task (defaults to selectedDate, productivity)
appState.completeTask(id)            // Mark complete (+20 energy)
appState.deleteTask(id)              // Remove task
appState.setSelectedDate(date)       // View a different date

// Debug
appState.debugAdvanceDay()           // Move forward one day
appState.debugGoBackDay()            // Move back one day
appState.debugPopulateSampleTasks()  // Add sample test data
appState.debugResetAll()             // Full state reset
```

## Data Models

### Task (`lib/models/task.dart`)
```dart
enum TaskCategory { nutrition, movement, productivity, hygiene }

class Task {
  final String id;
  final String title;
  final DateTime dueDate;
  final TaskCategory category;
  bool isCompleted;
}
```

### Bird (`lib/models/bird.dart`)
```dart
class Bird {
  static const int maxEnergy = 100;
  static const int energyPerTask = 20;

  int energy;
  bool isOnAdventure;

  bool get canGoOnAdventure => energy >= maxEnergy;
}
```