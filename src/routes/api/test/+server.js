import { json } from '@sveltejs/kit';
import { db } from '$lib/db';

export async function GET() {
    try {
        const result = await db.query('SELECT NOW()');

        return json({
            success: true,
            time: result.rows[0]
        });

    } catch (error) {
        return json({
            success: false,
            error: error.message
        });
    }
}