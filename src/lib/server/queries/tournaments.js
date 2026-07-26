import db from '../db.js';

export function getAllTournaments() {
	const stmt = db.prepare(`
		SELECT t.*, 
			(SELECT COUNT(*) FROM tournament_players tp WHERE tp.tournament_id = t.id) as player_count
		FROM tournaments t
		ORDER BY t.created_at DESC
	`);
	return stmt.all();
}

export function getTournamentById(id) {
	const stmt = db.prepare('SELECT * FROM tournaments WHERE id = ?');
	return stmt.get(id);
}

export function createTournament({ name }) {
	const stmt = db.prepare("INSERT INTO tournaments (name, status) VALUES (?, 'pending')");
	const result = stmt.run(name);
	return result.lastInsertRowid;
}

export function updateTournament(id, { name, status }) {
	const stmt = db.prepare('UPDATE tournaments SET name = ?, status = ? WHERE id = ?');
	stmt.run(name, status, id);
}

export function deleteTournament(id) {
	const stmt = db.prepare('DELETE FROM tournaments WHERE id = ?');
	stmt.run(id);
}

// Enrollment Operations

export function getTournamentPlayers(tournamentId) {
	const stmt = db.prepare(`
		SELECT tp.*, p.name, p.rating
		FROM tournament_players tp
		JOIN players p ON tp.player_id = p.id
		WHERE tp.tournament_id = ?
		ORDER BY tp.wins DESC, tp.losses ASC, p.rating DESC
	`);
	return stmt.all(tournamentId);
}

export function getPlayersNotInTournament(tournamentId) {
	const stmt = db.prepare(`
		SELECT * FROM players
		WHERE id NOT IN (
			SELECT player_id FROM tournament_players WHERE tournament_id = ?
		)
		ORDER BY name ASC
	`);
	return stmt.all(tournamentId);
}

export function addPlayerToTournament(tournamentId, playerId) {
	// Verify tournament is pending
	const tournament = getTournamentById(tournamentId);
	if (!tournament) {
		throw new Error('Tournament not found');
	}
	if (tournament.status !== 'pending') {
		throw new Error('Cannot add players to an ongoing or completed tournament.');
	}

	const stmt = db.prepare('INSERT INTO tournament_players (tournament_id, player_id) VALUES (?, ?)');
	stmt.run(tournamentId, playerId);
}

export function removePlayerFromTournament(tournamentId, playerId) {
	// Verify tournament is pending
	const tournament = getTournamentById(tournamentId);
	if (!tournament) {
		throw new Error('Tournament not found');
	}
	if (tournament.status !== 'pending') {
		throw new Error('Cannot remove players from an ongoing or completed tournament.');
	}

	const stmt = db.prepare('DELETE FROM tournament_players WHERE tournament_id = ? AND player_id = ?');
	stmt.run(tournamentId, playerId);
}
