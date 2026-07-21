# ♟ Chess Tournament Management System

A Flutter application for managing chess tournaments. The app allows users to manage players and tournaments, assign players to tournaments, generate random matches, and display tournament rankings. Player and tournament data are stored locally using SQLite, while Riverpod is used for state management.

---

## Features

### Player Management
- Add new players
- View player list
- Edit player details
- Delete players
- Store player data in SQLite

### Tournament Management
- Create tournaments
- View tournament list
- Edit tournament details
- Delete tournaments
- Select tournament date using a Date Picker

### Tournament Players
- Assign players to a tournament
- Save assigned players
- View assigned players

### Match System
- Randomly pair players
- Randomly select a winner for each match
- Store match results in SQLite
- Display generated matches

### Rankings
- Calculate winners from match results
- Display the top 3 ranked players
- Medal-based ranking display

---

## Tech Stack

- Flutter
- Dart
- Riverpod
- SQLite (sqflite)

---

## Project Structure

```
lib/
│
├── database/
│   └── database_helper.dart
│
├── models/
│   ├── player.dart
│   ├── tournament.dart
│   └── match.dart
│
├── providers/
│   ├── player_provider.dart
│   ├── tournament_provider.dart
│   ├── tournament_player_provider.dart
│   └── match_provider.dart
│
├── screens/
│   ├── splash_screen.dart
│   ├── home_screen.dart
│   ├── players_screen.dart
│   ├── add_player_screen.dart
│   ├── tournaments_screen.dart
│   ├── add_tournament_screen.dart
│   ├── tournament_details_screen.dart
│   ├── manage_players_screen.dart
│   ├── match_screen.dart
│   └── ranking_screen.dart
│
└── main.dart
```

---

## Database

The application uses SQLite with the following tables:

### Players
- id
- name
- age
- rating
- country

### Tournaments
- id
- name
- location
- date

### Tournament Players
- id
- tournamentId
- playerId

### Matches
- id
- tournamentId
- player1Id
- player2Id
- winnerId
- round

---

## How to Run

1. Clone the repository

```
https://github.com/tharuni2503/Chess-Tournament-Management-System.git```

2. Open the project

```
cd Chess-Tournament-Management-System
```

3. Install dependencies

```
flutter pub get
```

4. Run the application

```
flutter run
```

---

## Screenshots

Add screenshots of the following screens:

- Splash Screen
- Home Screen
- Players
- Add Player
- Tournaments
- Add Tournament
- Tournament Details
- Manage Players
- Matches
- Rankings

---

## Future Improvements

- Knockout tournament rounds
- Match history
- Search and filter players
- Player statistics
- Export tournament results
- Cloud database support
- Dark mode

---

## Assignment Requirements Covered

- Player CRUD
- Tournament CRUD
- Add players to tournaments
- Random match generation
- Random winner selection
- Store match results
- Display final rankings
- Flutter + Riverpod + SQLite

---

## Author

**Lodi Tharuni**

GitHub: https://github.com/tharuni2503

LinkedIn: https://www.linkedin.com/in/loditharuni