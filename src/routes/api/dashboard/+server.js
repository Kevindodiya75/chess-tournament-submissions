import { json } from '@sveltejs/kit';
import { db } from '$lib/db';

export async function GET() {
	try {
		const players = await db.query(
			'SELECT COUNT(*) FROM players'
		);

		const tournaments = await db.query(
			'SELECT COUNT(*) FROM tournaments'
		);

		const matches = await db.query(
			'SELECT COUNT(*) FROM matches'
		);

		const topPlayer = await db.query(`
			SELECT name, rating
			FROM players
			ORDER BY rating DESC
			LIMIT 1
		`);

		return json({
			totalPlayers: Number(players.rows[0].count),
			totalTournaments: Number(tournaments.rows[0].count),
			totalMatches: Number(matches.rows[0].count),
			topPlayer:
				topPlayer.rows.length > 0
					? topPlayer.rows[0]
					: {
							name: "No Player",
							rating: 0
					  }
		});
	}
	catch (error) {
		console.error(error);

		return json(
			{ error: error.message },
			{ status: 500 }
		);
	}
}