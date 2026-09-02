# ♚ Chess Tournament Management System

A production-ready, client-side Chess Tournament Management System web application built with **Svelte** and **Dexie.js (IndexedDB)**. Features complete offline player & tournament CRUD operations, random pairing engine with **BYE** assignment for odd player counts, real-time match simulation & winner selection, live dynamic standings, and a **Winners Podium Modal**.

---

## 🌟 Key Features

1. **Player Management (CRUD)**
   - **Create:** Register players with `ID`, `Name`, optional `FIDE Rating`, and timestamp.
   - **Read:** Search players by Name/ID and filter by rated vs unrated status.
   - **Update:** Edit existing player names or FIDE ratings.
   - **Delete:** Remove players with confirmation modal (safeguard prevents deleting players enrolled in active tournaments).

2. **Tournament Management & Registration (CRUD)**
   - **Create:** Set up tournaments with `Name`, `Date`, `Total Rounds`, and `Status` (`Draft`, `In Progress`, `Completed`).
   - **Filter:** Dashboard view filterable by tournament status.
   - **Player Association:** Enrol players into a tournament (minimum **4 players required** to start).

3. **Random Pairing & Match Simulation Engine**
   - **Pairing:** Random pairing for each round.
   - **Odd Player BYE Handling:** Automatically awards +1 point to odd players who haven't received a BYE yet.
   - **Winner Selection:** Real-time winner pick (`Player 1 Win`, `Player 2 Win`, or `Draw (½-½)`) or single-click **Simulate All Round Matches**.

4. **Leaderboard & Winners Podium**
   - **Point System:** Win = 1 pt, Draw = 0.5 pt, Loss = 0 pt, BYE = 1 pt.
   - **Tie-Breaker:** Ranks by points descending, wins descending, and FIDE rating descending.
   - **Winners Podium Modal:** Displays 1st, 2nd, and 3rd place champions upon tournament completion.

---

## 🛠️ Technology Stack & Architecture

- **Framework:** Svelte (Vite SPA)
- **Database & Persistence:** Dexie.js (IndexedDB for offline relational browser storage)
- **Styling:** Custom CSS with a modern Chess dark theme (`Cinzel` & `Inter` typography)
- **Testing:** Vitest for pairing logic and score calculation

---

## 🚀 How to Run Locally

### Prerequisites
- Node.js (`v18+` or `v24+`)
- npm (`v9+` or `v11+`)

### Steps
1. **Install Dependencies:**
   ```bash
   npm install
   ```

2. **Start Local Development Server:**
   ```bash
   npm run dev
   ```
   Open your browser and navigate to `http://localhost:5173`.

3. **Run Automated Unit Tests:**
   ```bash
   npm test
   ```

4. **Build for Production:**
   ```bash
   npm run build
   ```

---

## 🌐 Live Demo & Deployment Setup

This application is fully client-side and requires no backend server.

### Deploying to GitHub Pages
1. Build static output:
   ```bash
   npm run build
   ```
2. Deploy `dist/` directory to your repository's `gh-pages` branch.

### Deploying to Vercel / Netlify
1. Connect your repository to Vercel or Netlify.
2. Set **Build Command:** `npm run build`
3. Set **Output Directory:** `dist`
