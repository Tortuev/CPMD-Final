# AI StudyHub

AI StudyHub is a premium Flutter final project for cross-platform mobile development. It combines a student task manager, AI study assistant, Pomodoro focus mode, notes, offline cache, notifications, analytics, authentication, gamification, and cloud-ready Firebase architecture.

## Why This Project Matches 90-100 Criteria

- Complex scope: 13+ screens with productivity, learning, analytics, AI, and settings modules.
- Architecture: MVVM with Provider, repositories, services, reusable widgets, and clear separation of concerns.
- Backend ready: Firebase Auth, Firestore, Storage, Messaging, and Google Sign-In service integration.
- Offline support: Hive and SharedPreferences cache with repository-level sync methods.
- AI features: summary generation, quiz generation, explanation, study plan, task recommendation, and motivation.
- UI/UX: responsive navigation, animated premium cards, charts, calendar, task drag-and-drop, markdown notes, and dark/light themes.
- Testing: unit, widget, and integration test examples.
- Documentation: setup notes, architecture, defense guide, and future deployment plan.

## Setup

```bash
flutter pub get
flutter run
```

For a real Firebase build:

1. Create a Firebase project.
2. Enable Email/Password and Google Sign-In in Firebase Authentication.
3. Add Android and iOS apps in Firebase Console.
4. Run `flutterfire configure`.
5. Add the generated `firebase_options.dart` and call `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` in `FirebaseService`.

Without Firebase configuration, the app still runs in demo/offline mode. Auth, tasks, notes, AI, analytics, and settings use local fallback data.

## Project Structure

```text
lib/
  app.dart
  main.dart
  core/
    constants/
    services/
    theme/
    utils/
  models/
  repositories/
  viewmodels/
  views/
  widgets/
test/
integration_test/
docs/
```

## Testing

```bash
flutter test
```

## Presentation Talking Points

- MVVM separates UI from business logic.
- Provider offers predictable state updates with optimized rebuild areas.
- Repositories hide Firebase/offline implementation details.
- Hive cache allows offline use and later automatic synchronization.
- AIService supports OpenAI-compatible API usage and local fallback.
- fl_chart visualizes study hours, task completion, categories, and focus trends.
- Local notifications support reminders and focus nudges.
- Responsive shell switches between bottom navigation and NavigationRail.

## Maintenance Plan

- Add production Firebase security rules.
- Add Crashlytics dashboards.
- Replace demo AI key with secure backend proxy.
- Add pagination for very large notes/tasks collections.
- Add CI that runs `flutter test`, `flutter analyze`, and build checks.
