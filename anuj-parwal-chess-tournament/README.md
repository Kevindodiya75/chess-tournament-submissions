# Chess Tournament Management System

A simple web application for managing chess players and tournaments. The application supports player management, tournament management, random match generation, match results, final rankings and browser-based data storage.

## Live Demo

[Open the Live Chess Tournament Management System](https://chess-tournament-manager.netlify.app/)

## Features

### Player Management

- Add new players
- View all players
- Edit player details
- Delete players
- Validate player name, email and rating
- Prevent duplicate email addresses

### Tournament Management

- Create tournaments
- View all tournaments
- Edit upcoming tournaments
- Delete tournaments
- Select exactly four players for a tournament
- Display tournament status

### Match System

- Randomly shuffle selected players
- Generate two semifinal matches
- Randomly select a winner for each match
- Create a final match
- Create a third-place match
- Store all match results

### Final Rankings

- Display first-place winner
- Display second-place winner
- Display third-place winner
- Show player names and ratings
- Preserve final rankings after refresh

### Data Storage

- Store players and tournaments using IndexedDB
- Save matches and rankings
- Automatically save application changes
- Restore saved data after browser refresh

## Technology Used

- Svelte
- JavaScript
- Vite
- IndexedDB
- HTML
- CSS

## Project Structure

```text
src/
├── components/
│   ├── MatchBoard.svelte
│   ├── PlayerForm.svelte
│   ├── PlayerList.svelte
│   ├── PlayerManager.svelte
│   ├── RankingTable.svelte
│   ├── TournamentForm.svelte
│   ├── TournamentList.svelte
│   └── TournamentManager.svelte
├── lib/
│   ├── database.js
│   └── tournament.js
├── App.svelte
├── app.css
└── main.js
```

## Installation

Make sure Node.js and npm are installed.

Open the project folder and install the required packages:

```bash
npm install
```

Start the development server:

```bash
npm run dev
```

Open the local website address displayed in the terminal.

## Production Build

Create a production build using:

```bash
npm run build
```

Preview the production build using:

```bash
npm run preview
```

## How the Tournament Works

1. Add at least four chess players.
2. Create a tournament.
3. Select exactly four players.
4. Start the tournament.
5. The application randomly pairs the players.
6. Two semifinal matches are generated.
7. Winners proceed to the final match.
8. Semifinal losers play the third-place match.
9. The application displays first, second and third positions.
10. Match results and rankings are saved in IndexedDB.

## Tournament Format

The current application uses a four-player knockout format:

```text
Four Players
     ↓
Two Semifinals
     ↓
Final and Third-Place Match
     ↓
First, Second and Third Rankings
```

## Data Persistence

The application uses IndexedDB to store data in the browser. Players, tournaments, matches and rankings remain available after refreshing or reopening the website in the same browser.

## Current Limitations

- Each tournament requires exactly four players.
- Data is stored locally in the user's browser.
- Data is not shared between different browsers or devices.
- The application does not use a backend server.

## Author

Anuj Parwal