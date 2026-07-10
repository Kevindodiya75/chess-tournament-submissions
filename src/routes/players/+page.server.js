import pool from '$lib/db';

export async function load() {
	const result = await pool.query(
		'SELECT * FROM players ORDER BY id'
	);

	return {
		players: result.rows
	};
}

export const actions = {
	addPlayer: async ({ request }) => {
		const data = await request.formData();

		const name = data.get('name');
		const age = data.get('age');
		const rating = data.get('rating');

		await pool.query(
			'INSERT INTO players (name, age, rating) VALUES ($1, $2, $3)',
			[name, age, rating]
		);
	},

	deletePlayer: async ({ request }) => {
		const data = await request.formData();

		const id = data.get('id');

		await pool.query(
			'DELETE FROM players WHERE id = $1',
			[id]
		);
	}
};