import pool from '$lib/db';

export async function load() {
	const tournaments = await pool.query(
		'SELECT * FROM tournaments ORDER BY id'
	);

	const matches = await pool.query(`
		SELECT
			m.id,
			t.name AS tournament_name,
			p1.name AS player1,
			p2.name AS player2,
			w.name AS winner
		FROM matches m
		JOIN tournaments t ON m.tournament_id = t.id
		JOIN players p1 ON m.player1_id = p1.id
		JOIN players p2 ON m.player2_id = p2.id
		JOIN players w ON m.winner_id = w.id
		ORDER BY m.id
	`);

	return {
		tournaments: tournaments.rows,
		matches: matches.rows
	};
}

export const actions = {
	generateMatches: async ({ request }) => {

		const data = await request.formData();

		const tournament_id = data.get('tournament_id');

		const result = await pool.query(
			`SELECT player_id
			 FROM tournament_players
			 WHERE tournament_id=$1`,
			[tournament_id]
		);

		const players = result.rows.map(r => r.player_id);

if (players.length < 2) {
	return {
		success: false,
		message: 'Not enough players assigned to this tournament.'
	};
}
		// Shuffle players
		for (let i = players.length - 1; i > 0; i--) {
			const j = Math.floor(Math.random() * (i + 1));
			[players[i], players[j]] = [players[j], players[i]];
		}

		// Remove old matches
		await pool.query(
			'DELETE FROM matches WHERE tournament_id=$1',
			[tournament_id]
		);

		// Create matches
		for (let i = 0; i < players.length - 1; i += 2) {

			const player1 = players[i];
			const player2 = players[i + 1];

			const winner =
				Math.random() < 0.5 ? player1 : player2;

			await pool.query(
				`INSERT INTO matches
				(tournament_id, player1_id, player2_id, winner_id)
				VALUES ($1,$2,$3,$4)`,
				[tournament_id, player1, player2, winner]
			);
		}
	}
};