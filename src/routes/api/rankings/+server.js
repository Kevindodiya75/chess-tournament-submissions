import { json } from '@sveltejs/kit';
import { db } from '$lib/db';

export async function GET() {

    try {

        const result = await db.query(`
            SELECT
                id,
                name,
                country,
                rating
            FROM players
            ORDER BY rating DESC;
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