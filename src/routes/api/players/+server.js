import * as db from "$lib/db.js";

export async function GET() {
    try {
        const players = await db.getPlayers();
        return new Response(JSON.stringify(players), {
            headers: { "Content-Type": "application/json" },
        });
    } catch (error) {
        return new Response(JSON.stringify({ error: error.message }), {
            status: 500,
            headers: { "Content-Type": "application/json" },
        });
    }
}
