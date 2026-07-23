# Chess Tournament Management System

A production-ready, client-side **Chess Tournament Management System** built with **Svelte 5** and **Vite** using pure **JavaScript**. This dashboard operates completely offline, persisting state to `localStorage` through a centralized database utility, and features a responsive admin panel layout with Dark Mode support.

---

## 🔗 Links
* **GitHub Repository**: [https://github.com/vinayagam7472/Chess-Tournament-Management-System](https://github.com/vinayagam7472/Chess-Tournament-Management-System)
* **Live Website**: [https://chess-tournament-management-system-navy.vercel.app](https://chess-tournament-management-system-navy.vercel.app)

---

## 🚀 Key Features

* **Interactive Admin Dashboard**: Quick stats displaying total players, active tournaments, completed matches, global standings leader, and details of the next upcoming scheduled event.
* **Player CRUD Management**: Full player registry (Add, Edit, Delete with confirmations) validating ages, non-negative ELO ratings, country assignments, and name uniqueness.
* **Tournament Organization**: Create and manage events with automated state derivation (`Upcoming`, `Ongoing`, `Completed` derived from tournament schedules and match outcomes).
* **Flexible Roster Registration**: Register players to tournaments with a capacity cap protector, name searches, and a "Select All" toggle.
* **Three-Step Match Pairing Engine**:
  1. **Generate Pairings**: Shuffles rosters randomly using the Fisher-Yates algorithm, pairs players sequentially, and manages odd counts automatically by assigning a "Bye" (counts as +1 point).
  2. **Result Entry**: Records wins, losses, or draws manually, or randomizes pending round results instantly.
  3. **Auto Rankings Sync**: Standings recalculate automatically whenever a result is submitted.
* **Enhanced Standings**: Aggregates standings with chess scoring rules (Win = 1 pt, Draw = 0.5 pt, Bye = 1 pt, Loss = 0 pt), games played, win percentages, and sorts automatically (Points -> Win % -> ELO).
* **Global Search & Filter**: Realtime queries to locate players, match histories, and events.
* **Light / Dark Themes**: Full variables-driven theme toggle that remembers user preferences.
* **Modern UI & Toast Alerts**: Custom overlays, modals, tables, badges, loaders, and toast alerts.

---

## 📂 Project Structure

```
src/
├── components/
│   ├── Player/
│   │   ├── PlayerForm.svelte         # Renders the player insert/edit modal
│   │   └── PlayerList.svelte         # Renders the sortable player table
│   │
│   ├── Tournament/
│   │   ├── TournamentCard.svelte     # Summary card for tournaments
│   │   ├── TournamentDetails.svelte  # Lists rosters & round results
│   │   ├── TournamentForm.svelte     # Renders event scheduler modal
│   │   └── TournamentPlayerManager.svelte # Manages registered rosters
│   │
│   ├── Match/
│   │   ├── MatchGenerator.svelte     # Step-by-step match result panel
│   │   └── MatchHistory.svelte       # Searchable history of matchups
│   │
│   ├── Ranking/
│   │   └── RankingTable.svelte       # Display standings with medals
│   │
│   ├── Navbar/
│   │   └── Navbar.svelte             # Responsive sidebar & mobile menu
│   │
│   └── UI/
│       ├── Badge.svelte              # Status chip tags
│       ├── Button.svelte             # Customized layout buttons
│       ├── Card.svelte               # Visual container cards
│       ├── EmptyState.svelte         # Illustrative empty-panel views
│       ├── Icon.svelte               # Centralized inline SVG icons
│       ├── Input.svelte              # Form field inputs with validations
│       ├── Loader.svelte             # Loading spinners
│       ├── Modal.svelte              # Backdrop overlays
│       ├── SearchBar.svelte          # Custom input queries
│       └── ToastContainer.svelte     # Sliders for notifications
│
├── stores/
│   ├── playerStore.js                # Core player state (CRUD actions)
│   ├── tournamentStore.js            # Core tournament state & syncing
│   ├── matchStore.js                 # Pairing generator & rankings derivation
│   ├── toastStore.js                 # Global alert notifications queue
│   └── routeStore.js                 # Routing tab & theme management
│
├── utils/
│   ├── database.js                   # Centralized Local Storage adapter
│   ├── ranking.js                    # Formula logic for chess points
│   └── shuffle.js                    # Fisher-Yates array shuffling
│
├── routes/
│   ├── Dashboard.svelte              # Main admin metrics view
│   ├── Players.svelte                # Player tab view
│   ├── Tournaments.svelte            # Tournament tab view
│   ├── Matches.svelte                # Match Generator/History tabs
│   └── Rankings.svelte               # Leaderboard tab view
│
├── App.svelte                        # Shell orchestrator and tab router
├── app.css                           # Color design system & responsive utility variables
└── main.js                           # App entry mounting point
```

---

## 🛠️ Technologies Used

* **Svelte 5**: Leverages reactive stores and component markup.
* **Vite**: Ultra-fast build and bundler tool.
* **JavaScript**: Modern ES6+ syntax (no TypeScript dependencies).
* **HTML5 & CSS3**: Vanilla CSS design tokens with custom styling (no Tailwind or UI framework bloat).
* **LocalStorage API**: Safe, local data persistence.

---

## 🚀 Installation & Local Run

Follow these instructions to run the application locally:

### 1. Prerequisites
Make sure you have [Node.js](https://nodejs.org/) installed (v18+ recommended).

### 2. Clone the Repository & Navigate
```bash
# Navigate to the project directory
cd "Chess Tournament Management System"
```

### 3. Install Dependencies
```bash
npm install
```

### 4. Start Development Server
```bash
npm run dev
```
Open your browser and navigate to the local link displayed in the terminal (usually `http://localhost:5173`).

---

## 📦 Production Build

To compile a minified production bundle ready for hosting:

```bash
npm run build
```

This compiles static HTML, JS, and CSS files into a `dist/` folder.

---

## ☁️ Deployment Instructions

### Vercel Deployment
You can host this project on Vercel in seconds:
1. Install Vercel CLI: `npm install -g vercel`
2. Run `vercel` in the workspace root.
3. Select defaults. Vercel will auto-detect the Vite project configuration and deploy the static build from the `dist/` directory.

### GitHub Pages
To publish the static output to GitHub Pages:
1. Set the correct base path in `vite.config.js` if deploying to a subdirectory (e.g. `base: '/chess-tournament-system/'`).
2. Run `npm run build`.
3. Push the content of the `dist/` folder to your `gh-pages` branch.

---

## 🔮 Future Improvements

1. **Swiss Pairing System**: Standard Swiss pairings rule to match players with similar points instead of random shuffling in later rounds.
2. **Interactive Elo Adjustments**: Update players' ELO ratings dynamically based on match results using the official FIDE Elo coefficient equations.
3. **Data Export/Import**: Backup tournament profiles, rosters, and match histories as JSON or CSV files.
4. **Custom Match Times**: Schedule specific matches for custom times and input custom round details.
