import pool from '$lib/db';

export async function load() {
	const result = await pool.query(
		'SELECT * FROM tournaments ORDER BY id'
	);

	return {
		tournaments: result.rows
	};
}

export const actions = {
	addTournament: async ({ request }) => {
		const data = await request.formData();

		const name = data.get('name');
		const location = data.get('location');
		const tournament_date = data.get('tournament_date');

		await pool.query(
			'INSERT INTO tournaments (name, location, tournament_date) VALUES ($1, $2, $3)',
			[name, location, tournament_date]
		);
	},

	deleteTournament: async ({ request }) => {
		const data = await request.formData();

		const id = data.get('id');

		await pool.query(
			'DELETE FROM tournaments WHERE id = $1',
			[id]
		);
	}
};