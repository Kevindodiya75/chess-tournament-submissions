# Chess Tournament Management System - Setup Guide

## Overview
This is a full-featured Chess Tournament Management System built with **SvelteKit** and **PostgreSQL**. It provides complete CRUD operations for managing players, tournaments, matches, and real-time rankings.

## Features

✅ **Player Management** - Create, read, update, delete players with ELO ratings  
✅ **Tournament Management** - Create tournaments, manage status (draft/active/completed)  
✅ **Add Players to Tournaments** - Manage tournament participation  
✅ **Random Match Generation** - Automatically generate random pairings by round  
✅ **Match Results** - Record match outcomes with random or manual winner selection  
✅ **Rankings Display** - View live rankings with top 3 podium and detailed statistics  
✅ **Beautiful UI** - Responsive, modern interface with Svelte  

## Prerequisites

- **Node.js** (v16+)
- **PostgreSQL** (v12+)
- **npm** or **yarn**

## Installation & Setup

### 1. Install Dependencies
```bash
npm install
```

### 2. Create PostgreSQL Database

```sql
CREATE DATABASE chess;
```

### 3. Configure Environment Variables

Create a `.env.local` file in the project root:

```env
DB_USER=postgres
DB_HOST=localhost
DB_NAME=chess
DB_PASSWORD=postgres123
DB_PORT=5432
```

**Update these values to match your PostgreSQL configuration.**

### 4. Run the Development Server

```bash
npm run dev
```

The application will automatically initialize the database schema on startup.

Visit: **http://localhost:5173**

## Project Structure

```
src/
├── lib/
│   └── db.js                    # Database connection & queries
├── routes/
│   ├── +layout.svelte          # Navigation layout
│   ├── +layout.server.js       # Server initialization
│   ├── +page.svelte            # Home page
│   ├── api/
│   │   └── players/+server.js  # API endpoint for players
│   ├── players/
│   │   ├── +page.server.js     # Server actions for CRUD
│   │   └── +page.svelte        # Players UI
│   ├── tournaments/
│   │   ├── +page.server.js     # Tournament actions
│   │   └── +page.svelte        # Tournament UI
│   ├── matches/
│   │   ├── +page.server.js     # Match management actions
│   │   └── +page.svelte        # Match UI
│   └── rankings/
│       ├── +page.server.js     # Rankings queries
│       └── +page.svelte        # Rankings display
```

## Database Schema

### Players Table
- `id` (PRIMARY KEY)
- `name` (UNIQUE)
- `email`
- `elo_rating` (default: 1200)
- `created_at`

### Tournaments Table
- `id` (PRIMARY KEY)
- `name`
- `description`
- `status` (draft/active/completed)
- `created_at`, `started_at`, `ended_at`

### Tournament_Players Table
- `id` (PRIMARY KEY)
- `tournament_id` (FOREIGN KEY)
- `player_id` (FOREIGN KEY)

### Matches Table
- `id` (PRIMARY KEY)
- `tournament_id` (FOREIGN KEY)
- `player1_id`, `player2_id` (FOREIGN KEYS)
- `winner_id` (FOREIGN KEY)
- `round`
- `created_at`, `completed_at`

## Usage Guide

### Step 1: Create Players
1. Navigate to **Players** section
2. Click "Add New Player"
3. Enter player name and email (optional)
4. Players start with 1200 ELO rating by default

### Step 2: Create a Tournament
1. Go to **Tournaments** section
2. Click "Create New Tournament"
3. Enter tournament name and description
4. Tournament starts in "draft" status

### Step 3: Add Players to Tournament
1. Click "Add Player" button on tournament card
2. Select players from the list
3. Players are now registered for the tournament

### Step 4: Start Tournament
1. Click "Start" button on tournament card
2. Tournament status changes to "active"
3. You can now generate matches

### Step 5: Generate Matches
1. Go to **Matches** section
2. Select your tournament
3. Click "Generate Round 1 Matches" (or next round)
4. The system randomly pairs available players

### Step 6: Record Results
For each match, you can:
- Click a player name to mark them as winner
- Click "Random" to let the system pick a random winner
- System calculates points and updates rankings automatically

### Step 7: View Rankings
1. Go to **Rankings** section
2. Select your tournament
3. View:
   - 🥇 1st Place (Gold)
   - 🥈 2nd Place (Silver)
   - 🥉 3rd Place (Bronze)
   - Full standings with win rates and statistics

## API Endpoints

### GET `/api/players`
Returns list of all players

## Key Features Implementation

### Random Match Generation
- Prevents players from playing twice in same round
- Shuffles available players randomly
- Creates balanced pairings

### Rankings Calculation
- Points = Number of wins
- Displayed in order of total points
- Shows win rate percentage
- Displays total matches played

### Database Transactions
- Cascade deletes for data integrity
- Unique constraints prevent duplicate entries
- Indexes for performance optimization

## Troubleshooting

### Database Connection Error
- Verify PostgreSQL is running
- Check credentials in `.env.local`
- Ensure database `chess` exists

### Port Already in Use
```bash
npm run dev -- --port 5174
```

### Database Schema Not Created
- The schema auto-initializes on first run
- Check browser console and terminal for errors
- Manually run `initializeDatabase()` if needed

## Building for Production

```bash
npm run build
```

Preview production build:
```bash
npm run preview
```

## Tech Stack

- **Frontend**: SvelteKit, Svelte 5, Vite
- **Backend**: SvelteKit (server actions)
- **Database**: PostgreSQL
- **Driver**: pg (node-postgres)
- **Code Quality**: Prettier

## Performance Notes

- Indexed queries for tournament/match lookups
- Efficient aggregation for rankings
- Parameterized queries prevent SQL injection
- Connection pooling with pg Pool

## Future Enhancements

- User authentication & roles
- Player profile pages
- Tournament brackets visualization
- ELO rating updates based on results
- Match history and statistics
- Export tournament results (CSV/PDF)
- Real-time notifications

## License

MIT - Open source and free to use

## Support

For issues or questions, check the database initialization logs or verify your PostgreSQL setup.
