#live link {https://chess-tournament-sunny-123abc.netlify.app}

# Chess Tournament Management System

A full-stack web application for managing chess tournaments — register players, create tournaments, run randomized matches, and view final rankings.

## Tech Stack

- **Frontend:** Svelte + Vite, JavaScript
- **Backend:** Node.js, Express
- **Database:** SQLite (via Node's built-in `node:sqlite` module)

## Features

### Player Management
- Create, view, update, and delete players
- Each player has a name and a rating

### Tournament Management
- Create, view, update, and delete tournaments
- Register players into a specific tournament

### Match System
- Randomly pairs registered players using a Fisher-Yates shuffle
- Randomly selects a winner for each match
- Match results are stored in the database

### Rankings
- Displays the top 3 players (1st, 2nd, 3rd) in a tournament, ranked by number of match wins

## Project Structure
chess-tournament/
├── server/ # Express backend + SQLite database
│ └── index.js
├── client/ # Svelte frontend
│ └── src/
│ └── App.svelte
└── README.md
## Getting Started

### Prerequisites
- Node.js (v22 or later recommended, for built-in SQLite support)

### 1. Clone the repository
```bash
git clone https://github.com/Saikiran58ravula/chess-tournament-management.git
cd chess-tournament-management
```

### 2. Start the backend
```bash
cd server
npm install
node index.js
```
The API will run on `http://localhost:3001`

### 3. Start the frontend
In a new terminal:
```bash
cd client
npm install
npm run dev
```
The app will run on `http://localhost:5173`

## API Endpoints

| Method | Endpoint                              | Description                          |
|--------|----------------------------------------|---------------------------------------|
| GET    | /players                              | List all players                      |
| POST   | /players                              | Create a player                       |
| PUT    | /players/:id                          | Update a player                       |
| DELETE | /players/:id                          | Delete a player                       |
| GET    | /tournaments                          | List all tournaments                  |
| POST   | /tournaments                          | Create a tournament                   |
| PUT    | /tournaments/:id                      | Update a tournament                   |
| DELETE | /tournaments/:id                      | Delete a tournament                   |
| POST   | /tournaments/:id/players               | Register a player into a tournament   |
| POST   | /tournaments/:id/generate-matches      | Randomly generate matches             |
| GET    | /tournaments/:id/matches               | View all matches for a tournament     |
| GET    | /tournaments/:id/rankings              | View top 3 rankings for a tournament  |

## Demo

A demo video walking through all features is available here: [ADD YOUR VIDEO LINK HERE]

## Author

Saikiran Ravula
