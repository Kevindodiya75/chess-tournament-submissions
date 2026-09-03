# Chess Tournament Manager

A Chess Tournament Management System built with **Svelte 5 (SvelteKit) + JavaScript**, backed by a **SQLite** database.

## Features

- **Player management** — create, read, update, and delete players (name, email, rating), persisted in SQLite.
- **Tournament management** — create, read, update, and delete tournaments, and register/remove players for a tournament.
- **Random match system** — a "Generate random round" action randomly pairs all registered players, randomly decides a winner for each pairing, and records the results. An odd number of players gets a random bye (an automatic win) for that round.
- **Rankings** — standings are ranked by wins (ties broken by fewer losses, then rating), with the top 3 shown on a podium (🥇 🥈 🥉).

## Tech stack

- [SvelteKit](https://svelte.dev/docs/kit) (Svelte 5, JavaScript, no TypeScript)
- [better-sqlite3](https://github.com/WiseLibs/better-sqlite3) for the SQLite database
- Plain CSS, no UI framework

## Project structure

```
src/
  lib/server/
    db.js        # SQLite connection + schema
    repo.js      # data access layer (players, tournaments, matches, standings)
  routes/
    +layout.svelte              # nav bar + global styles
    +page.svelte                # home page
    players/                    # player list + CRUD UI
    tournaments/                # tournament list + CRUD UI
    tournaments/[id]/           # tournament detail: roster, rounds, rankings
    api/players/                # REST API for players
    api/tournaments/            # REST API for tournaments, rosters, matches
```

## Getting started

Requires Node.js 20+.

```bash
npm install
npm run dev -- --open
```

The app runs at `http://localhost:5173`. A SQLite database file is created automatically at `data/chess-tournament.sqlite` on first run — no setup required.

### Production build

```bash
npm run build
node build
```

This uses `@sveltejs/adapter-node`, producing a standalone Node server in `build/`. Set `PORT` (default `3000`) and optionally `DATABASE_PATH` to control where the SQLite file is stored.

## How it works

1. **Add players** on the `/players` page.
2. **Create a tournament** on the `/tournaments` page, then open it.
3. On the tournament page, **register players** from the dropdown.
4. Click **Generate random round** to randomly pair the registered players and randomly resolve each match's winner. Click it again for subsequent rounds — pairings and winners are re-randomized each time.
5. The **Rankings** section updates live, showing the full standings table and a podium for 1st, 2nd, and 3rd place based on total wins.

## Data model

- `players` — id, name, email, rating
- `tournaments` — id, name, description, status (`pending` → `active` once the first round is generated)
- `tournament_players` — join table linking players to tournaments
- `matches` — tournament_id, round, player1_id, player2_id, winner_id, is_bye

## Notes

- Every mutation goes through a REST API under `/api/*`, which the pages call from the client and then re-fetch page data — the SQLite database is the single source of truth for all CRUD and match/ranking data.
- The random round generator is transactional: either all matches for a round are recorded, or none are.
