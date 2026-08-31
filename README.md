# ♟️ Chess Tournament Management System

A robust mobile application built with **Flutter** and **Riverpod** to manage players, schedule tournaments, simulate matches with dynamic pairings, and track live podium rankings using local **SQLite** storage.

---

## 🚀 Features

- **Player Management (CRUD):** 
  - Add, edit, view, and delete player profiles.
  - Local persistent storage with data validation.

- **Tournament Management (CRUD):** 
  - Create and manage tournaments.
  - Dynamically enroll multiple registered players into tournament rosters.

- **Automated Match Engine:** 
  - Randomly pairs enrolled players.
  - Simulates match outcomes (**Win / Loss / Draw**).
  - Automatically records scores and match histories directly into SQLite.

- **Leaderboard & Podium Standings:** 
  - Real-time database queries sorting player performance.
  - Dynamic display for **1st, 2nd, and 3rd place** winners.

- **Responsive Design:** 
  - Dynamic scaling across multiple screen resolutions using `flutter_screenutil`.

---

## 🛠️ Tech Stack & Architecture

- **Framework:** [Flutter](https://flutter.dev/) (Dart)
- **State Management:** [Riverpod](https://riverpod.dev/) (`AsyncNotifier` pattern)
- **Local Database:** [SQLite (`sqflite`)](https://pub.dev/packages/sqflite) with relational schemas and foreign key constraints
- **UI Responsiveness:** [`flutter_screenutil`](https://pub.dev/packages/flutter_screenutil)
- **Architecture:** Feature-first clean architecture

---

## 📁 Project Structure

```text
lib/
├── controllers/       # Riverpod state providers and AsyncNotifiers
├── database/          # SQLite database helper, tables, and CRUD operations
├── features/
│   ├── leaderboard/   # Podium standings and ranking logic
│   ├── matches/       # Matchmaking engine and simulation screens
│   ├── players/       # Player CRUD screens and forms
│   └── tournaments/   # Tournament creation and roster management
├── models/            # Data models (Player, Tournament, Match)
├── widgets/           # Reusable UI components
└── main.dart          # Application entry point