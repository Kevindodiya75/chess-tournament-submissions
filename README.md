# Chess Tournament Manager

A browser-based Chess Tournament Management System built with **Svelte** and **JavaScript**, using an in-browser **SQLite** database (via `sql.js`) persisted to IndexedDB.

## Features

- **Player Management**: Create, read, update, and delete players.
- **Tournament Management**: Create, read, update, and delete tournaments.
- **Add Players to Tournaments**: Enroll players into a tournament.
- **Random Match System**: Knockout bracket with random pairings and random winners.
- **Final Rankings**: Displays 1st, 2nd, and 3rd place after the tournament completes.

## Tech Stack

- Svelte 3
- JavaScript
- Rollup
- SQLite (sql.js in the browser)

## Getting Started

```bash
npm install
npm run build
npm start
```

Open `http://localhost:5000` in your browser.

For development with auto-rebuild:

```bash
npm run dev
```

In another terminal, serve the `public` folder:

```bash
npm start
```

## Scripts

- `npm run build` — bundle the app into `public/build`
- `npm run dev` — watch source files and rebuild on change
- `npm start` — serve `public` on `http://localhost:5000`

## Live Demo (GitHub Pages)

A GitHub Actions workflow in `.github/workflows/deploy.yml` is included. After pushing this repository to GitHub:

1. Go to **Settings → Pages**.
2. Set the source to the `gh-pages` branch.
3. The workflow will build and publish the `public` folder automatically on every push to `main`.

Alternatively, you can deploy the `public` folder to any static hosting service.

## Project Structure

```
chess-tournament-submission/
├── public/               # Static assets and bundled output
│   ├── index.html
│   ├── global.css
│   └── sql-wasm-browser.wasm
├── src/
│   ├── main.js
│   ├── App.svelte
│   ├── Players.svelte
│   ├── Tournaments.svelte
│   ├── TournamentDetail.svelte
│   └── db.js
├── rollup.config.js
└── package.json
```

## Notes

- The database is persisted in the browser using IndexedDB. Clearing browser data will reset it.
- The match engine uses a knockout format. For 4+ players, a consolation match determines 3rd place.
- This project follows the assignment requirements: player CRUD, tournament CRUD, add players to tournaments, random matches, and final rankings.
