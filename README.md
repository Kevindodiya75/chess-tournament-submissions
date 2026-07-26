# Chess Tournament Management System

A cross-platform mobile application for organizing and running chess tournaments — managing players, generating pairings, recording match results, and tracking standings — built with Flutter.

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Riverpod
- **Local Database:** SQLite (via `sqflite`)
- **Platforms:** Android, iOS, Web

## Features

- **Tournament Management** — create tournaments, configure formats, and view tournament details
- **Player Management** — add players and manage tournament rosters
- **Match Management** — generate pairings and record match results
- **Rankings / Standings** — live leaderboard based on results
- **Dashboard** — home screen overview of active tournaments and quick stats
- **Local Persistence** — all data stored offline in a local SQLite database

## Project Structure

```
lib/
├── core/
│   ├── routes.dart              # App navigation/route definitions
│   └── theme.dart                # App-wide theming
├── database/
│   └── database_helper.dart     # SQLite setup, schema, and queries
├── models/
│   ├── match.dart
│   ├── match_model.dart
│   ├── player.dart
│   ├── tournament.dart
│   └── tournament_player.dart
├── providers/
│   ├── match_provider.dart      # Riverpod state for matches
│   ├── player_provider.dart     # Riverpod state for players
│   └── tournament_provider.dart # Riverpod state for tournaments
├── screens/
│   ├── home/
│   │   └── home_screen.dart
│   ├── match/
│   │   └── match_screen.dart
│   ├── player/
│   │   ├── add_player_screen.dart
│   │   └── player_list_screen.dart
│   ├── ranking/
│   │   └── ranking_screen.dart
│   └── tournament/
│       ├── add_tournament_screen.dart
│       ├── manage_players_screen.dart
│       ├── tournament_details_screen.dart
│       └── tournament_list_screen.dart
├── services/
│   └── tournament_engine.dart   # Core tournament/pairing logic
├── widgets/
│   └── dashboard_card.dart      # Reusable dashboard UI component
└── main.dart                     # App entry point
```


## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed and configured
- Android Studio / Xcode (for mobile builds) or Chrome (for web)

### Setup

```bash
# Install dependencies
flutter pub get

# Run on a connected device or emulator
flutter run

# Run in Chrome (web)
flutter run -d chrome
```

### Build

```bash
# Android
flutter build apk

# iOS
flutter build ios

# Web
flutter build web
```

## Status

complete


