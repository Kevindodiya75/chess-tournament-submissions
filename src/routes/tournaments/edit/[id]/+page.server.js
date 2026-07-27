import pool from '$lib/db';
import { redirect } from '@sveltejs/kit';

export async function load({ params }) {
	const result = await pool.query(
		'SELECT * FROM tournaments WHERE id = $1',
		[params.id]
	);

	return {
		tournament: result.rows[0]
	};
}

export const actions = {
	updateTournament: async ({ request, params }) => {
		const data = await request.formData();

		const name = data.get('name');
		const location = data.get('location');
		const tournament_date = data.get('tournament_date');

		await pool.query(
			`UPDATE tournaments
			 SET name=$1,
			     location=$2,
			     tournament_date=$3
			 WHERE id=$4`,
			[name, location, tournament_date, params.id]
		);

		throw redirect(303, '/tournaments');
	}
};