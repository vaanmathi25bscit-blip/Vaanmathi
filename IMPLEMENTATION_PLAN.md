# Hourvia — Local Community Volunteer Hours Log (Implementation Plan)

## Goal
Build **Hourvia**, a local community volunteer hours log mobile application that helps individuals record, manage, and track their community volunteer activities, organizations, and impact goals offline-first.

## Screens & Bottom Navigation
1. **Home (Dashboard)** — Summary of total hours, monthly progress toward goal, streak/active organizations, category breakdown, and recent volunteer entries with quick "+ Log Hours" action.
2. **Log (Activities)** — Searchable, filterable list of all logged volunteer activities (by category, organization, status: Pending / Verified) with edit and delete support.
3. **Goals (Impact)** — Monthly/yearly volunteer hour targets, milestone badges, category distribution bars, and organization leaderboard.
4. **Profile (Settings)** — Light/Dark theme toggle, volunteer name & goal editor, export hours log (CSV/summary), and sample data reset.

## Data Model & Local Persistence (Offline-First)
- `VolunteerEntry`: `id`, `title`, `organization`, `category`, `date`, `hours`, `supervisor`, `notes`, `status` (`verified` | `pending`), `createdAt`.
- `VolunteerGoal`: `monthlyTargetHours`, `yearlyTargetHours`, `volunteerName`, `darkMode`.
- Stored locally using `shared_preferences` as JSON, with pre-seeded sample community entries on first launch so the app feels immediately useful.

## Theme & Folder Structure (`Source-Code/lib/`)
Material 3 design system with a warm civic teal (`#0F766E`) primary seed, amber (`#D97706`) accent, and full Light + Dark theme support.

```text
Source-Code/
  pubspec.yaml
  analysis_options.yaml
  lib/
    main.dart
    theme/
      app_theme.dart
    models/
      volunteer_entry.dart
      volunteer_settings.dart
    services/
      storage_service.dart
    providers/
      hourvia_controller.dart
    screens/
      home_shell.dart
      dashboard_screen.dart
      activities_screen.dart
      goals_screen.dart
      profile_screen.dart
      entry_form_sheet.dart
    widgets/
      stat_card.dart
      entry_tile.dart
      progress_ring.dart
  test/
    hourvia_controller_test.dart
```

## Milestones
| Milestone | Deliverable |
|---|---|
| M1 | Project scaffold, Material 3 light/dark theme, models, and storage service |
| M2 | State controller (`ChangeNotifier`) with CRUD, filtering, stats, and goal calculations |
| M3 | Dashboard screen with progress ring, stat cards, and recent logs |
| M4 | Activities screen with search, category filter chips, and Add/Edit bottom sheet |
| M5 | Goals & Impact screen with milestone badges and organization breakdown |
| M6 | Profile/Settings screen, CSV export copy, and unit tests |

## Verification
Run `flutter pub get`, `flutter analyze`, and `flutter test` from `common-template/Source-Code/` once the Flutter SDK is installed.
