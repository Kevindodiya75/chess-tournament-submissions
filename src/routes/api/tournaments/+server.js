import { json } from '@sveltejs/kit';
import { db } from '$lib/db';

// GET ALL TOURNAMENTS
export async function GET() {
	try {

		const result = await db.query(
			'SELECT * FROM tournaments ORDER BY id'
		);

		return json(result.rows);

	} catch (error) {

		console.error(error);

		return json(
			{ error: error.message },
			{ status: 500 }
		);

	}
}

// ADD TOURNAMENT
export async function POST({ request }) {

	const tournament = await request.json();

	try {

		await db.query(
			`INSERT INTO tournaments
			(name, location, start_date, end_date)
			VALUES($1,$2,$3,$4)`,

			[
				tournament.name,
				tournament.location,
				tournament.start_date,
				tournament.end_date
			]
		);

		return json({
			success: true
		});

	} catch (error) {

		console.error(error);

		return json({
			success: false,
			error: error.message
		});

	}
}