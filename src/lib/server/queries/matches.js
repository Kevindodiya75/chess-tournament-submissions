import db from '../db.js';

export function getTournamentMatches(tournamentId) {
	const stmt = db.prepare(`
		SELECT m.*, 
			p1.name as player1_name, p1.rating as player1_rating,
			p2.name as player2_name, p2.rating as player2_rating,
			pw.name as winner_name
		FROM matches m
		JOIN players p1 ON m.player1_id = p1.id
		LEFT JOIN players p2 ON m.player2_id = p2.id
		LEFT JOIN players pw ON m.winner_id = pw.id
		WHERE m.tournament_id = ?
		ORDER BY m.round DESC, m.id ASC
	`);
	return stmt.all(tournamentId);
}

export function getCurrentRound(tournamentId) {
	const stmt = db.prepare('SELECT MAX(round) as max_round FROM matches WHERE tournament_id = ?');
	const row = stmt.get(tournamentId);
	return row && row.max_round ? row.max_round : 0;
}

export function generateRoundMatches(tournamentId) {
	// Execute everything in a single transaction manually
	db.exec('BEGIN TRANSACTION');
	try {
		// 1. Fetch tournament
		const getTournament = db.prepare('SELECT * FROM tournaments WHERE id = ?');
		const tournament = getTournament.get(tournamentId);
		if (!tournament) {
			throw new Error('Tournament not found.');
		}
		if (tournament.status === 'completed') {
			throw new Error('Cannot play matches in a completed tournament.');
		}

		// 2. Fetch enrolled players
		const getPlayers = db.prepare(`
			SELECT tp.player_id, tp.wins, tp.losses, p.name, p.rating 
			FROM tournament_players tp
			JOIN players p ON tp.player_id = p.id
			WHERE tp.tournament_id = ?
		`);
		const players = getPlayers.all(tournamentId);
		if (players.length < 2) {
			throw new Error('Need at least 2 players to start a round.');
		}

		// 3. Determine round number
		const getRound = db.prepare('SELECT COALESCE(MAX(round), 0) + 1 as next_round FROM matches WHERE tournament_id = ?');
		const nextRound = getRound.get(tournamentId).next_round;

		// 4. Shuffle players using Fisher-Yates
		const shuffled = [...players];
		for (let i = shuffled.length - 1; i > 0; i--) {
			const j = Math.floor(Math.random() * (i + 1));
			const temp = shuffled[i];
			shuffled[i] = shuffled[j];
			shuffled[j] = temp;
		}

		// Prepared statements for insertion and updates
		const insertMatch = db.prepare(`
			INSERT INTO matches (tournament_id, player1_id, player2_id, winner_id, round)
			VALUES (?, ?, ?, ?, ?)
		`);
		const incrementWin = db.prepare(`
			UPDATE tournament_players 
			SET wins = wins + 1 
			WHERE tournament_id = ? AND player_id = ?
		`);
		const incrementLoss = db.prepare(`
			UPDATE tournament_players 
			SET losses = losses + 1 
			WHERE tournament_id = ? AND player_id = ?
		`);
		const updatePlayerRating = db.prepare(`
			UPDATE players 
			SET rating = ? 
			WHERE id = ?
		`);

		// Helper to calculate new ELO ratings
		const calculateElo = (ratingW, ratingL) => {
			const expectedW = 1 / (1 + Math.pow(10, (ratingL - ratingW) / 400));
			const kFactor = 32;
			const newW = Math.round(ratingW + kFactor * (1 - expectedW));
			const newL = Math.round(ratingL + kFactor * (0 - (1 - expectedW)));
			return { newW, newL: Math.max(100, newL) }; // Min rating of 100
		};

		// 5. Walk through and pair
		for (let i = 0; i < shuffled.length; i += 2) {
			if (i + 1 < shuffled.length) {
				// Regular Match
				const p1 = shuffled[i];
				const p2 = shuffled[i+1];
				// Play simulated match (random winner)
				const p1Wins = Math.random() < 0.5;
				const winner = p1Wins ? p1 : p2;
				const loser = p1Wins ? p2 : p1;

				// Calculate new ratings
				const { newW, newL } = calculateElo(winner.rating, loser.rating);

				insertMatch.run(tournamentId, p1.player_id, p2.player_id, winner.player_id, nextRound);
				incrementWin.run(tournamentId, winner.player_id);
				incrementLoss.run(tournamentId, loser.player_id);
				
				// Update ratings in players table
				updatePlayerRating.run(newW, winner.player_id);
				updatePlayerRating.run(newL, loser.player_id);
			} else {
				// Bye round for odd player
				const byePlayer = shuffled[i];
				insertMatch.run(tournamentId, byePlayer.player_id, null, byePlayer.player_id, nextRound);
				incrementWin.run(tournamentId, byePlayer.player_id);
			}
		}

		// 6. If tournament is 'pending', transition it to 'ongoing'
		if (tournament.status === 'pending') {
			const updateStatus = db.prepare("UPDATE tournaments SET status = 'ongoing' WHERE id = ?");
			updateStatus.run(tournamentId);
		}

		db.exec('COMMIT');
		return nextRound;
	} catch (error) {
		db.exec('ROLLBACK');
		throw error;
	}
}

export function completeTournament(tournamentId) {
	const stmt = db.prepare("UPDATE tournaments SET status = 'completed' WHERE id = ?");
	stmt.run(tournamentId);
}
