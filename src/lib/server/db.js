import { DatabaseSync } from 'node:sqlite';
import { join } from 'path';

// Define the database path at the root of the project
const dbPath = join(process.cwd(), 'chess.db');

let db;
try {
	db = new DatabaseSync(dbPath);
	// Enable foreign keys
	db.exec('PRAGMA foreign_keys = ON;');
	
	// Create tables if they do not exist
	db.exec(`
		CREATE TABLE IF NOT EXISTS players (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			name TEXT NOT NULL,
			rating INTEGER DEFAULT 1200,
			created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
		);

		CREATE TABLE IF NOT EXISTS tournaments (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			name TEXT NOT NULL,
			status TEXT CHECK(status IN ('pending', 'ongoing', 'completed')) DEFAULT 'pending',
			created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
		);

		CREATE TABLE IF NOT EXISTS tournament_players (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			tournament_id INTEGER NOT NULL,
			player_id INTEGER NOT NULL,
			wins INTEGER DEFAULT 0,
			losses INTEGER DEFAULT 0,
			FOREIGN KEY(tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
			FOREIGN KEY(player_id) REFERENCES players(id) ON DELETE CASCADE,
			UNIQUE(tournament_id, player_id)
		);

		CREATE TABLE IF NOT EXISTS matches (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			tournament_id INTEGER NOT NULL,
			player1_id INTEGER NOT NULL,
			player2_id INTEGER,
			winner_id INTEGER,
			round INTEGER NOT NULL,
			created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
			FOREIGN KEY(tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
			FOREIGN KEY(player1_id) REFERENCES players(id) ON DELETE CASCADE,
			FOREIGN KEY(player2_id) REFERENCES players(id) ON DELETE CASCADE,
			FOREIGN KEY(winner_id) REFERENCES players(id) ON DELETE CASCADE
		);
	`);
	
	console.log('Database initialized successfully at:', dbPath);
} catch (error) {
	console.error('Failed to initialize SQLite database:', error);
	throw error;
}

export default db;
