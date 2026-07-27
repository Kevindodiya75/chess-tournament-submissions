
# Chess Tournament Management System

## Features

Participant Management

  * Add new participants.
  * View all registered participants.
  * Remove participants when necessary.
  * Edit the registered participants.

Tournament Management

  * Create new tournaments.
  * Select participants for each tournament.
  * Edit tournament.
  * Delete tournament.
  * Store tournament information locally.

Automatic Match Generation

  * Randomly pair participants.
  * Simulate match winners.
  * Progress winners through each round until a champion is determined.

Results

  * Display every round of the tournament.
  * Show match pairings and winners.
  * Delete tournament results if required.

Rankings

  * Display the final rankings after tournament completion.
  * Show first, second, and third-place players.

Local Storage

  * Tournament, participant, result, and ranking data are stored using the browser's Local Storage, allowing data to persist across page refreshes.

## Technologies Used

SvelteKit
Svelte Stores
JavaScript
HTML5
CSS3
Local Storage API

## Project Structure

src/
│
├── lib/
│   ├── stores/
│   │   ├── users.js
│   │   ├── Tournament.js
│   │   ├── Results.js
│   │   └── ranking.js
│   │
│   └── nav-bar.svelte
│
├── routes/
│   ├── +page.svelte
|   ├── +layout.svelte
│   ├── Participants/
|   |   └── +page.svelte
│   ├── Tournament/
|   |   └── +page.svelte
│   └── Result/
|       └── +page.svelte
│
└── app.html

## Installation

1. Clone the repository.

git clone https://github.com/Kishan626/chess-tournament-submissions.git

2. Navigate to the project directory.

cd chess-tournament-management-system

3. Install dependencies.

npm install

4. Start the development server.

npm run dev

5. Open the application in your browser.

http://localhost:5173
live demo - https://chess-tournament-submissions-zeta.vercel.app/

## Usage

1. Add participants from the Participants page.
2. Create a tournament and select participants.
3. Open the Results page.
4. Click Begin the Tournament.
5. The system automatically:

   * Creates match pairings.
   * Simulates winners.
   * Advances players through each round.
   * Declares the final rankings.
6. View the generated results and rankings.

## Future Improvements

* Swiss-system tournament support.
* Round-robin tournament support.
* Manual result entry.
* Player ratings (ELO).
* Authentication and user roles.
* Database integration (MongoDB, PostgreSQL, etc.).
* PDF result reports.
* Tournament statistics and analytics.

## Screenshots

Add screenshots of the following pages:

Home Page
![home](images/home.png)
Participants Page
![participants](images/participants.png)
Tournament Creation Page
![tournament](images/tournament.png)
Tournament Results
![result](images/result.png)
Rankings
![ranks](images/ranks.png)
