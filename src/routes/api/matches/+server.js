import { json } from '@sveltejs/kit';
import { db } from '$lib/db';

// GET ALL MATCHES
export async function GET() {
    try {
        const result = await db.query(`
            SELECT
                m.id,
                p1.name AS player1,
                p2.name AS player2,
                t.name AS tournament,
                m.played_on,
                w.name AS winner
            FROM matches m
            JOIN players p1 ON m.player1_id = p1.id
            JOIN players p2 ON m.player2_id = p2.id
            JOIN tournaments t ON m.tournament_id = t.id
            LEFT JOIN players w ON m.winner_id = w.id
            ORDER BY m.id;
        `);

        return json(result.rows);

    } catch (error) {

        console.error(error);

        return json(
            { error: error.message },
            { status: 500 }
        );
    }
}

// ADD MATCH
export async function POST({ request }) {

    const match = await request.json();

    try {

        await db.query(
            `
            INSERT INTO matches
            (tournament_id, player1_id, player2_id, winner_id, played_on)
            VALUES($1,$2,$3,$4,$5)
            `,
            [
                Number(match.tournament_id),
                Number(match.player1_id),
                Number(match.player2_id),
                Number(match.winner_id),
                match.played_on
            ]
        );

        return json({
            success: true,
            message: "Match Added Successfully"
        });

    } catch (error) {

        console.error(error);

        return json({
            success: false,
            error: error.message
        });

    }
}