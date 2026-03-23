# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Birdo Tasks is a gamified Flutter task management app with a bird companion. Users complete tasks to charge their bird's energy and send it on adventures. The app targets web (Chrome) primarily, but also supports iOS/Android/macOS.

## Common Commands

```bash
flutter pub get              # Install dependencies
flutter run -d chrome        # Run on web (recommended)
flutter run                  # Run on native (iOS/Android/macOS)
flutter analyze              # Static analysis (uses flutter_lints)
flutter test                 # Run tests
```

## Architecture

### State Management
- **Provider** with a single `AppState` (ChangeNotifier) in `lib/app_state.dart`
- Access via `context.read<AppState>()` or `Consumer<AppState>` for reactive rebuilds
- All business logic lives in `AppState`

### Persistence
- **SharedPreferences** with JSON serialization — all tasks loaded into memory at startup
- Pattern: add a storage key, serialize with `jsonEncode`/`jsonDecode`, save on mutation
- Follow existing patterns in `AppState._saveTasks()` and `loadTasks()`

### Key Conventions
- **Date handling**: Always use `appState.today` instead of `DateTime.now()` — this respects the debug time-travel feature
- **Date normalization**: Use the `_dateOnly()` helper to strip time components when comparing dates
- **ID generation**: Tasks use `DateTime.now().millisecondsSinceEpoch.toString()` as IDs
- **Theme**: Custom design system in `lib/theme/` — use `BirdoColors`, `BirdoCard`, `BirdoButton` components
- **Font**: Google Fonts (Rubik) applied globally via theme
- **DevicePreview**: Enabled in `main.dart` for responsive testing

### Data Models
- **Task** (`lib/models/task.dart`): Has id, title, dueDate, category (nutrition/movement/productivity/hygiene), isCompleted
- **Bird** (`lib/models/bird.dart`): Energy system (max 100, +20 per completed task), adventure mechanic

### Debug Menu
Bottom of screen provides time-travel controls (`debugAdvanceDay`/`debugGoBackDay`), sample data population, and full reset. Use this for testing date-dependent logic.

## Dependencies
- `provider` — state management
- `flutter_svg` — SVG rendering
- `device_preview` — responsive device previewing
- `shared_preferences` — local persistence
- `google_fonts` — typography (Rubik)
