import db from '../db.js';

export function getAllPlayers() {
	const stmt = db.prepare('SELECT * FROM players ORDER BY name ASC');
	return stmt.all();
}

export function getPlayerById(id) {
	const stmt = db.prepare('SELECT * FROM players WHERE id = ?');
	return stmt.get(id);
}

export function createPlayer({ name, rating }) {
	const stmt = db.prepare('INSERT INTO players (name, rating) VALUES (?, ?)');
	const result = stmt.run(name, rating || 1200);
	return result.lastInsertRowid;
}

export function updatePlayer(id, { name, rating }) {
	const stmt = db.prepare('UPDATE players SET name = ?, rating = ? WHERE id = ?');
	stmt.run(name, rating || 1200, id);
}

export function deletePlayer(id) {
	// Check if player is enrolled in any tournament that is 'ongoing'
	const checkStmt = db.prepare(`
		SELECT COUNT(*) as count 
		FROM tournament_players tp
		JOIN tournaments t ON tp.tournament_id = t.id
		WHERE tp.player_id = ? AND t.status = 'ongoing'
	`);
	const check = checkStmt.get(id);
	if (check && check.count > 0) {
		throw new Error("Cannot delete a player who is currently in an ongoing tournament.");
	}

	const stmt = db.prepare('DELETE FROM players WHERE id = ?');
	stmt.run(id);
}
