import { json } from '@sveltejs/kit';
import { db } from '$lib/db';

// GET all tournament-player records
export async function GET() {
	try {
		const result = await db.query(`
			SELECT
				tp.id,
				t.name AS tournament_name,
				p.name AS player_name
			FROM tournament_players tp
			JOIN tournaments t
				ON tp.tournament_id = t.id
			JOIN players p
				ON tp.player_id = p.id
			ORDER BY tp.id
		`);

		return json(result.rows);

	} catch (error) {

		console.log(error);

		return json(
			{ error: error.message },
			{ status: 500 }
		);

	}
}

// ADD player to tournament
export async function POST({ request }) {

	const data = await request.json();

	try {

		await db.query(
			`INSERT INTO tournament_players
			(tournament_id, player_id)
			VALUES ($1,$2)`,

			[
				Number(data.tournament_id),
				Number(data.player_id)
			]
		);

		return json({
			success: true
		});

	} catch (error) {

		console.log(error);

		return json({
			success: false,
			error: error.message
		});

	}

}