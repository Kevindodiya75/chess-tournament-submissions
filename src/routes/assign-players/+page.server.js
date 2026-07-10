import pool from '$lib/db';

export async function load() {
	const tournaments = await pool.query(
		'SELECT * FROM tournaments ORDER BY id'
	);

	const players = await pool.query(
		'SELECT * FROM players ORDER BY id'
	);

	const assigned = await pool.query(`
		SELECT
			tournament_players.id,
			tournaments.name AS tournament_name,
			players.name AS player_name
		FROM tournament_players
		JOIN tournaments
			ON tournament_players.tournament_id = tournaments.id
		JOIN players
			ON tournament_players.player_id = players.id
		ORDER BY tournament_players.id
	`);

	return {
		tournaments: tournaments.rows,
		players: players.rows,
		assigned: assigned.rows
	};
}

export const actions = {
	assignPlayer: async ({ request }) => {
		const data = await request.formData();

		const tournament_id = data.get('tournament_id');
		const player_id = data.get('player_id');

		await pool.query(
			`INSERT INTO tournament_players
			(tournament_id, player_id)
			VALUES ($1, $2)`,
			[tournament_id, player_id]
		);
	},

	deleteAssignment: async ({ request }) => {
		const data = await request.formData();

		const id = data.get('id');

		await pool.query(
			'DELETE FROM tournament_players WHERE id=$1',
			[id]
		);
	}
};