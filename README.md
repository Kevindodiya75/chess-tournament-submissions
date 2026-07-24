# Chess Tournament Management System

A beginner-friendly web application for managing chess players, tournaments, matches, rankings, and dashboard statistics.

## Features

- Add, edit, and delete players
- Add, edit, and delete tournaments
- Generate random first-round player pairings
- Save players, tournaments, and matches in browser localStorage
- View generated matches and their statuses
- Calculate rankings from completed matches
- View player, tournament, and match totals on a dashboard
- Switch between pages using the built-in navigation bar

## Technology Used

- Svelte
- JavaScript
- Vite
- CSS
- Browser localStorage

## Installation

1. Clone or download this project.
2. Open a terminal in the project folder.
3. Install dependencies:

   ```bash
   npm install
   ```

4. Start the development server:

   ```bash
   npm run dev
   ```

## Build

Create an optimized production build with:

```bash
npm run build
```

## Folder Structure

```text
src/
  components/       Reusable Svelte components
  pages/            Main application pages
  stores/           Shared Svelte stores
  utils/            Storage, matching, and ranking helpers
  assets/           Global styles and static assets
```

## Screenshots

Add screenshots of the dashboard, player management, tournament management, matches, and rankings pages here.

## Future Improvements

- Assign registered players to tournaments through the interface
- Record match results and winners
- Add rounds beyond the first round
- Add tournament formats such as knockout and round-robin
- Add search and filtering
- Add automated tests

## Author

Madhavan G
