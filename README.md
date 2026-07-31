# Rook & Ranks — Chess Tournament Manager

A SvelteKit + Tailwind app for managing chess players, tournaments, match pairings, and rankings. All data is stored in the browser's `localStorage` — there's no backend.

## Stack

- SvelteKit (JavaScript, no TypeScript)
- Tailwind CSS
- Svelte stores for state, synced to `localStorage`

## Run it locally

```bash
npm install
npm run dev
```

Then open the URL Vite prints (usually `http://localhost:5173`).

## Open in VS Code

1. Unzip the project folder.
2. `code chess-tournament-manager` (or File → Open Folder).
3. Recommended extensions: **Svelte for VS Code** and **Tailwind CSS IntelliSense**.
4. Run `npm install` in the integrated terminal, then `npm run dev`.

## Deploy to Vercel

The project already uses `@sveltejs/adapter-auto`, which detects Vercel automatically at build time — no config needed.

**Option A — via GitHub:**
1. Push this folder to a new GitHub repo.
2. Go to [vercel.com/new](https://vercel.com/new), import the repo.
3. Framework preset: Vercel auto-detects **SvelteKit**. Leave build command (`npm run build`) and output as default.
4. Click **Deploy**.

**Option B — via Vercel CLI:**
```bash
npm install -g vercel
cd chess-tournament-manager
vercel
```
Follow the prompts; `vercel --prod` for a production deployment.

## Project structure

```
src/
  lib/
    components/   Reusable UI: Navbar, Sidebar, forms, tables, cards, Modal
    stores/        players.js, tournaments.js, matches.js (persisted to localStorage)
    utils/         shuffle.js, ranking.js, persisted.js, id.js
  routes/
    +layout.svelte          Sidebar + navbar shell
    +page.svelte             Dashboard
    players/+page.svelte     Player CRUD
    tournaments/+page.svelte Tournament CRUD + roster assignment
    matches/+page.svelte     Random pairing + result generation
    rankings/+page.svelte    Leaderboard with podium
```

## Notes

- Data persists per browser (via `localStorage`), so it won't sync across devices or browsers.
- Deleting a tournament also clears its match history.
- Rankings can be viewed overall or filtered to a single tournament.
