# ♟️ Chess Tournament Management System

A web app for managing chess players and tournaments, running a randomized
single-elimination bracket, and displaying final rankings (1st, 2nd, 3rd place).

Built with **Svelte + JavaScript** (Option 2 tech stack), using the browser's
`localStorage` as a lightweight persistent database (no backend server required).

## Features

- **Player Management** — Create, view, edit, and delete players (name + optional rating).
- **Tournament Management** — Create, view, edit, and delete tournaments; add/remove
  players before a tournament starts.
- **Random Match System** — Once started, players are randomly paired each round.
  Match winners are picked at random (simulating played games) and results are recorded.
  The bracket automatically advances winners round by round until a champion is decided.
- **3rd Place Match** — The two semi-final losers automatically play an extra match to
  decide 3rd place.
- **Final Rankings** — Once complete, the app displays 1st, 2nd, and 3rd place finishers.
- **Persistence** — All data is saved in `localStorage`, so it survives page refreshes.

## Tech Stack

- [Svelte](https://svelte.dev/) + [Vite](https://vitejs.dev/)
- Plain JavaScript (no TypeScript)
- `localStorage` for persistence (no external database/server needed)

## Project Structure

```
src/
├── lib/
│   ├── db.js                  # localStorage-backed CRUD layer (players, tournaments)
│   ├── stores.js              # Svelte reactive stores wrapping db.js
│   ├── matchEngine.js         # Random pairing, bracket progression, ranking logic
│   └── components/
│       ├── PlayerManager.svelte       # Player CRUD UI
│       ├── TournamentManager.svelte   # Tournament CRUD UI
│       └── TournamentDetail.svelte    # Player assignment, match system, rankings
├── App.svelte                 # Tab navigation / view routing
└── main.js                    # App entry point
```

## Getting Started

```bash
npm install
npm run dev       # starts local dev server (usually http://localhost:5173)
```

To build for production:

```bash
npm run build
npm run preview   # serve the production build locally
```

## How the Match System Works

1. Add players in the **Players** tab.
2. Create a tournament in the **Tournaments** tab and add players to it.
3. Click **Start Tournament** — this randomly pairs all players into Round 1
   (a bye is given automatically if the player count is odd).
4. Click **🎲 Play Round (Random Results)** to randomly decide each match's winner.
5. Click **Advance to Next Round** to pair up the winners for the next round.
6. Repeat until the final match is played. The two semi-final losers automatically
   play a 3rd place match.
7. The **Final Rankings** (🥇🥈🥉) are then displayed.

## Deployment

This is a static site (no backend), so it can be deployed to any static host, e.g.:

```bash
npm run build
# then deploy the generated dist/ folder to Vercel, Netlify, GitHub Pages, etc.
```
