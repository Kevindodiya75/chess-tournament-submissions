# Caissa | Chess Tournament Management System

A premium, modern chess tournament pairing and statistics tracker built with **SvelteKit**, **JavaScript**, and **SQLite (native node:sqlite)**.

---

## 🌟 Features & Design
- **Obsidian Dark Theme**: Designed with custom Vanilla CSS for visual excellence, including glassmorphism, responsive cards, and dynamic focus transitions.
- **Visual Podium**: Highlighting the top 3 players (Gold, Silver, Bronze) with varying podium heights and custom medals.
- **SvelteKit Server Loaders & Actions**: Uses idiomatic SvelteKit form actions (`use:enhance`) for smooth, progressive CRUD operations on players and tournaments.
- **Native SQLite Integration**: Implements the built-in `node:sqlite` (DatabaseSync) module in Node.js v22+; zero external C++ compiler tools or setup required.
- **Elo Ratings System**: Automatically updates players' Elo ratings dynamically after every match.

---

## ⚙️ Algorithms & Mechanics

### 1. Match Pairing Algorithm
- Players enrolled in a tournament are fetched from the database.
- A **Fisher-Yates shuffle** is executed on the array of players to avoid bias (preventing common issues like `Math.random() - 0.5`).
- The shuffled players are walked through two-by-two to create pairings:
  - If the player count is odd, the last player gets a **Bye** (which counts as an automatic win and adds 1 point to their standings).
  - For normal pairings, a simulated match winner is determined (`Math.random() < 0.5`).
- Pairing, match results, and win/loss count increments are saved atomically inside a SQLite **database transaction** to prevent partial failures.

### 2. Chess Elo Rating Calculation
When a match is simulated, players' ratings are adjusted using standard Chess Elo equations:
- Expected score for Player A:
  $$E_A = \frac{1}{1 + 10^{\frac{R_B - R_A}{400}}}$$
- Rating adjustment (using a $K$-factor of 32):
  $$R'_A = R_A + K \times (S_A - E_A)$$
  Where $S_A$ is 1 for a win and 0 for a loss.
- Rating adjustment is committed directly back to the global players profile.

---

## 🚀 Getting Started

### Prerequisites
- **Node.js LTS (version 22.5.0 or higher)** is required to run the native SQLite module. Verify your version:
  ```bash
  node -v
  ```

### Installation
1. Install dependencies:
   ```bash
   npm install
   ```

### Development
1. Run the local dev server:
   ```bash
   npm run dev
   ```
2. Open [http://localhost:5173](http://localhost:5173) in your browser.

### Production Build
To build and check the production bundle:
```bash
npm run build
npm run preview
```

---

## 📂 Project Structure
```text
src/
  lib/
    components/
      RankingBoard.svelte   → Standing table & Top 3 visual podium
    server/
      db.js                 → SQLite database connection & schema creator
      queries/
        players.js          → Player queries and CRUD operations
        tournaments.js      → Tournament and enrollment actions
        matches.js          → Fisher-Yates pairing, Elo adjustments, and transactions
    styles/
      app.css               → Premium global design layout and themes
  routes/
    +layout.svelte          → Header navbar, footer, HTML title tags
    +page.svelte            → Stats dashboard & Global leaderboard
    +page.server.js         → Server stats loader
    players/
      +page.svelte          → Registration form & player CRUD views
      +page.server.js       → Player SvelteKit actions
    tournaments/
      +page.svelte          → Tournament roster creator
      +page.server.js       → Tournament creator actions
      [id]/
        +page.svelte        → Details, enrollments, match pairings, standings
        +page.server.js     → Enrollment updates & round simulation actions
```
