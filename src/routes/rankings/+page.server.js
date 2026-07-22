import * as db from "$lib/db.js";

export async function load({ url }) {
    try {
        const tournamentId = parseInt(url.searchParams.get("tournament") || "");

        if (!tournamentId) {
            const tournaments = await db.getTournaments();
            return { tournaments, tournamentId: null, rankings: [], topThree: [], tournament: null };
        }

        const tournament = await db.getTournament(tournamentId);
        const rankings = await db.getTournamentRankings(tournamentId);
        const topThree = rankings.slice(0, 3);
        const tournaments = await db.getTournaments();

        return { tournaments, tournament, rankings, topThree, tournamentId };
    } catch (error) {
        console.error("Error loading rankings:", error);
        return {
            tournaments: [],
            tournament: null,
            rankings: [],
            topThree: [],
            tournamentId: null,
            error: error.message,
        };
    }
}
