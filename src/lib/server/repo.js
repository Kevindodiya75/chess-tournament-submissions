import { db } from './db.js';

// --- Players ---------------------------------------------------------

export function listPlayers() {
	return db.prepare('SELECT * FROM players ORDER BY name COLLATE NOCASE').all();
}

export function getPlayer(id) {
	return db.prepare('SELECT * FROM players WHERE id = ?').get(id);
}

export function createPlayer({ name, email, rating }) {
	const stmt = db.prepare('INSERT INTO players (name, email, rating) VALUES (?, ?, ?)');
	const info = stmt.run(name, email ?? null, rating ?? 1200);
	return getPlayer(info.lastInsertRowid);
}

export function updatePlayer(id, { name, email, rating }) {
	db.prepare('UPDATE players SET name = ?, email = ?, rating = ? WHERE id = ?').run(
		name,
		email ?? null,
		rating ?? 1200,
		id
	);
	return getPlayer(id);
}

export function deletePlayer(id) {
	db.prepare('DELETE FROM players WHERE id = ?').run(id);
}

// --- Tournaments -------------------------------------------------------

export function listTournaments() {
	return db
		.prepare(
			`SELECT t.*,
				(SELECT COUNT(*) FROM tournament_players tp WHERE tp.tournament_id = t.id) AS player_count
			 FROM tournaments t
			 ORDER BY t.created_at DESC`
		)
		.all();
}

export function getTournament(id) {
	return db.prepare('SELECT * FROM tournaments WHERE id = ?').get(id);
}

export function createTournament({ name, description }) {
	const info = db
		.prepare('INSERT INTO tournaments (name, description) VALUES (?, ?)')
		.run(name, description ?? null);
	return getTournament(info.lastInsertRowid);
}

export function updateTournament(id, { name, description, status }) {
	db.prepare('UPDATE tournaments SET name = ?, description = ?, status = ? WHERE id = ?').run(
		name,
		description ?? null,
		status ?? 'pending',
		id
	);
	return getTournament(id);
}

export function deleteTournament(id) {
	db.prepare('DELETE FROM tournaments WHERE id = ?').run(id);
}

export function listTournamentPlayers(tournamentId) {
	return db
		.prepare(
			`SELECT p.* FROM players p
			 JOIN tournament_players tp ON tp.player_id = p.id
			 WHERE tp.tournament_id = ?
			 ORDER BY p.name COLLATE NOCASE`
		)
		.all(tournamentId);
}

export function addPlayerToTournament(tournamentId, playerId) {
	db.prepare(
		'INSERT OR IGNORE INTO tournament_players (tournament_id, player_id) VALUES (?, ?)'
	).run(tournamentId, playerId);
}

export function removePlayerFromTournament(tournamentId, playerId) {
	db.prepare('DELETE FROM tournament_players WHERE tournament_id = ? AND player_id = ?').run(
		tournamentId,
		playerId
	);
}

// --- Matches -------------------------------------------------------

export function listMatches(tournamentId) {
	return db
		.prepare(
			`SELECT m.*,
				p1.name AS player1_name,
				p2.name AS player2_name,
				w.name AS winner_name
			 FROM matches m
			 LEFT JOIN players p1 ON p1.id = m.player1_id
			 LEFT JOIN players p2 ON p2.id = m.player2_id
			 LEFT JOIN players w ON w.id = m.winner_id
			 WHERE m.tournament_id = ?
			 ORDER BY m.round ASC, m.id ASC`
		)
		.all(tournamentId);
}

export function currentRound(tournamentId) {
	const row = db
		.prepare('SELECT MAX(round) AS r FROM matches WHERE tournament_id = ?')
		.get(tournamentId);
	return row?.r ?? 0;
}

function shuffle(array) {
	const result = array.slice();
	for (let i = result.length - 1; i > 0; i--) {
		const j = Math.floor(Math.random() * (i + 1));
		[result[i], result[j]] = [result[j], result[i]];
	}
	return result;
}

/**
 * Randomly pairs all players currently registered in the tournament into a
 * new round, randomly decides a winner for each pairing, and records the
 * results. Returns the created matches for that round.
 */
export function generateRandomRound(tournamentId) {
	const players = shuffle(listTournamentPlayers(tournamentId));
	const round = currentRound(tournamentId) + 1;

	const insertMatch = db.prepare(
		`INSERT INTO matches (tournament_id, round, player1_id, player2_id, winner_id, is_bye)
		 VALUES (?, ?, ?, ?, ?, ?)`
	);

	const created = db.transaction(() => {
		const matchIds = [];
		for (let i = 0; i < players.length; i += 2) {
			const player1 = players[i];
			const player2 = players[i + 1];

			if (!player2) {
				// odd player out gets a bye and automatically "wins" the round
				const info = insertMatch.run(tournamentId, round, player1.id, null, player1.id, 1);
				matchIds.push(info.lastInsertRowid);
				continue;
			}

			const winner = Math.random() < 0.5 ? player1 : player2;
			const info = insertMatch.run(tournamentId, round, player1.id, player2.id, winner.id, 0);
			matchIds.push(info.lastInsertRowid);
		}
		return matchIds;
	})();

	const placeholders = created.map(() => '?').join(',');
	return db
		.prepare(
			`SELECT m.*, p1.name AS player1_name, p2.name AS player2_name, w.name AS winner_name
			 FROM matches m
			 LEFT JOIN players p1 ON p1.id = m.player1_id
			 LEFT JOIN players p2 ON p2.id = m.player2_id
			 LEFT JOIN players w ON w.id = m.winner_id
			 WHERE m.id IN (${placeholders})`
		)
		.all(...created);
}

/**
 * Standings for a tournament: wins, losses, matches played, ranked by wins
 * (ties broken by fewer losses, then player rating).
 */
export function getStandings(tournamentId) {
	const players = listTournamentPlayers(tournamentId);
	const matches = db
		.prepare('SELECT * FROM matches WHERE tournament_id = ?')
		.all(tournamentId);

	const stats = new Map(
		players.map((p) => [p.id, { player: p, wins: 0, losses: 0, played: 0 }])
	);

	for (const m of matches) {
		if (m.is_bye) {
			const s = stats.get(m.player1_id);
			if (s) {
				s.wins += 1;
				s.played += 1;
			}
			continue;
		}
		const s1 = stats.get(m.player1_id);
		const s2 = stats.get(m.player2_id);
		if (s1) s1.played += 1;
		if (s2) s2.played += 1;
		if (m.winner_id === m.player1_id) {
			if (s1) s1.wins += 1;
			if (s2) s2.losses += 1;
		} else if (m.winner_id === m.player2_id) {
			if (s2) s2.wins += 1;
			if (s1) s1.losses += 1;
		}
	}

	return [...stats.values()].sort((a, b) => {
		if (b.wins !== a.wins) return b.wins - a.wins;
		if (a.losses !== b.losses) return a.losses - b.losses;
		return b.player.rating - a.player.rating;
	});
}
