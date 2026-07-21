# Chess Tournament Management System

A simple chess tournament manager built with Flutter, Dart, Riverpod and
SQLite. It lets you manage players, run tournaments with random matches, and
see the final rankings.

## Features

- Player management: create, view, rename and delete players.
- Tournament management: create, view, rename and delete tournaments.
- Add players to a tournament.
- Random match system: every pair of players meets once, and the winner of
  each match is chosen at random. The results are saved to the database.
- Rankings: players are ordered by number of wins, and the top three places
  (1st, 2nd, 3rd) are highlighted.

## Tech stack

- Dart and Flutter
- Riverpod for state management (`flutter_riverpod`)
- SQLite for storage (`sqflite`, with `sqflite_common_ffi` for desktop)

## Project structure

```
lib/
  main.dart                       App start-up and theme.
  models/
    player.dart                   Player data.
    tournament.dart               Tournament data.
    game_match.dart               A single match between two players.
    player_ranking.dart           A player's win count, used for rankings.
  data/
    database_helper.dart          All SQLite tables and queries.
  providers/
    players_provider.dart         State for the players list.
    tournaments_provider.dart     State for the tournaments list.
    tournament_detail_providers.dart  Players, matches and rankings of one
                                      tournament.
  screens/
    home_screen.dart              Main menu.
    players_screen.dart           Player list and CRUD.
    tournaments_screen.dart       Tournament list and CRUD.
    tournament_detail_screen.dart Add players and play the tournament.
    rankings_screen.dart          Final rankings.
  widgets/
    dialogs.dart                  Shared text-input and confirm dialogs.
```

## How to run

1. Install Flutter (https://docs.flutter.dev/get-started/install).
2. From this folder, download the packages:

   ```
   flutter pub get
   ```

3. Run the app on your device or as a desktop app:

   ```
   flutter run
   ```

   On Windows, Linux and macOS desktop the app uses `sqflite_common_ffi`, which
   is set up automatically in `main.dart`.

## How to use

1. Open **Players** and add a few players.
2. Open **Tournaments** and create a tournament.
3. Open the tournament, press **Add Player** to add players to it (at least
   two).
4. Press **Play Tournament** to pair the players and pick random winners.
5. Press **Rankings** to see the final 1st, 2nd and 3rd places.

## How the ranking works

Each player plays every other player once. A win counts as one point. Players
are then sorted from the most wins to the fewest, and the first three in that
list are 1st, 2nd and 3rd place.
