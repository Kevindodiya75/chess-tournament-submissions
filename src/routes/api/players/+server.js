import { json } from '@sveltejs/kit';
import { db } from '$lib/db';

// GET ALL PLAYERS
export async function GET() {
	try {
		const result = await db.query(
			'SELECT * FROM players ORDER BY id'
		);

		return json(result.rows);

	} catch (error) {

		console.error(error);

		return json({
			error: error.message
		}, { status: 500 });

	}
}

// ADD PLAYER
export async function POST({ request }) {

	const player = await request.json();

	console.log("Received Player:", player);

	try {

		await db.query(
			`INSERT INTO players(name, age, country, rating, email)
			VALUES($1,$2,$3,$4,$5)`,

			[
				player.name,
				Number(player.age),
				player.country,
				Number(player.rating),
				player.email
			]
		);

		return json({
			success: true,
			message: "Player Added Successfully"
		});

	} catch (error) {

		console.error(error);

		return json({
			success: false,
			error: error.message
		});

	}
    
}
