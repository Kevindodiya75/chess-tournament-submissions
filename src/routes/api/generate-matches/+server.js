import { json } from '@sveltejs/kit';
import { db } from '$lib/db';

export async function POST({ request }) {
    try {

        const { tournament_id } = await request.json();

        // Get all players of this tournament
        const players = await db.query(`
            SELECT player_id
            FROM tournament_players
            WHERE tournament_id = $1
            ORDER BY player_id
        `, [tournament_id]);

        const list = players.rows;

        if (list.length < 2) {
            return json({
                success: false,
                error: "Minimum 2 players required."
            });
        }

        // Delete old matches
        await db.query(
            `DELETE FROM matches WHERE tournament_id=$1`,
            [tournament_id]
        );

        // Generate matches
        for (let i = 0; i < list.length - 1; i += 2) {

            const player1 = list[i].player_id;
            const player2 = list[i + 1].player_id;

            // Random winner
            const winner =
                Math.random() < 0.5 ? player1 : player2;

            await db.query(
                `
                INSERT INTO matches
                (
                    tournament_id,
                    player1_id,
                    player2_id,
                    winner_id,
                    played_on
                )
                VALUES($1,$2,$3,$4,NOW())
                `,
                [
                    tournament_id,
                    player1,
                    player2,
                    winner
                ]
            );
        }

        return json({
            success: true,
            message: "Matches Generated Successfully"
        });

    }
    catch (error) {

        console.error(error);

        return json({
            success: false,
            error: error.message
        });
    }
}