# Chess Tournament Management System

A polished Svelte dashboard for administering chess tournaments from registration through match results and final standings. Data is stored locally in the browser, so the app is ready to run with no backend setup.

## Features

- Dashboard metrics, recent tournaments, activity, and quick actions
- Player CRUD with duplicate-email validation, profiles, search, and safe deletion
- Tournament creation, editing, capacity-aware player selection, reset, and deletion controls
- Fisher–Yates random pairing with automatic byes for odd player counts
- Random match winner simulation and winner-based next-round progression
- Live leaderboard with points, wins, losses, win rate, and a final podium
- Searchable Match Centre, export/import backup, local data reset confirmations, toast feedback, and responsive styling

## Technology

Svelte 5, JavaScript, HTML, CSS, and browser LocalStorage.

## Installation

```bash
npm install
npm run dev
```

## Production build

```bash
npm run build
```

The static output is written to `dist/` and can be deployed to Netlify, Vercel, GitHub Pages, or any static host.

## Project structure

```text
src/
  App.svelte              Dashboard, views, forms and interactive controls
  app.css                 Responsive design system
  utils/storage.js        Resilient LocalStorage persistence
  utils/tournament.js     Pairing, ranking and formatting utilities
```

## Tournament logic

The opening round uses a Fisher–Yates shuffle and sequentially pairs the shuffled player IDs. A lone player receives an automatically completed bye worth three points. Simulating a match selects one of its two players at random. When every match in a round is complete, its winners are shuffled and paired into the next round. The final surviving player becomes champion.

Rankings update automatically after every result: wins and byes award 3 points, losses award 0. Players are sorted by points, wins, win percentage, then rating.

## Data persistence and demo

The first visit starts with clearly seeded demo players and an event. Subsequent changes persist in LocalStorage. Use **Settings → Export data** before switching browsers or deploying a refreshed version; the same page supports JSON import.

For a demo recording, show: add player → create tournament → select participants → generate matches → simulate results → advance round → view rankings → export backup.
