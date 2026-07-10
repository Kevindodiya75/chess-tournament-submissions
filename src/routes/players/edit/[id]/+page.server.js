import pool from '$lib/db';

export async function load({ params }) {
	const result = await pool.query(
		'SELECT * FROM players WHERE id = $1',
		[params.id]
	);

	return {
		player: result.rows[0]
	};
}

export const actions = {
	updatePlayer: async ({ request, params }) => {
		const data = await request.formData();

		const name = data.get('name');
		const age = data.get('age');
		const rating = data.get('rating');

		await pool.query(
			`UPDATE players
			 SET name = $1,
			     age = $2,
			     rating = $3
			 WHERE id = $4`,
			[name, age, rating, params.id]
		);
	}
};