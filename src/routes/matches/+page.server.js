import * as db from "$lib/db.js";
import { fail } from "@sveltejs/kit";

export async function load({ url }) {
    try {
        const tournamentId = parseInt(url.searchParams.get("tournament") || "");
        
        if (!tournamentId) {
            const tournaments = await db.getTournaments();
            return { tournaments, tournamentId: null, matches: [], tournament: null };
        }

        const tournament = await db.getTournament(tournamentId);
        const matches = await db.getTournamentMatches(tournamentId);
        const tournaments = await db.getTournaments();

        return { tournaments, tournament, matches, tournamentId };
    } catch (error) {
        console.error("Error loading matches:", error);
        return { 
            tournaments: [], 
            tournament: null, 
            matches: [], 
            tournamentId: null,
            error: error.message 
        };
    }
}

export const actions = {
    generateMatches: async ({ request }) => {
        const data = await request.formData();
        const tournamentId = parseInt(data.get("tournamentId"));
        const round = parseInt(data.get("round") || "1");

        if (!tournamentId) {
            return fail(400, { error: "Tournament ID is required" });
        }

        try {
            const tournament = await db.getTournament(tournamentId);
            if (!tournament) {
                return fail(404, { error: "Tournament not found" });
            }

            const players = await db.getTournamentPlayers(tournamentId);
            if (players.length < 2) {
                return fail(400, { error: "Tournament must have at least 2 players" });
            }

            const matches = await db.generateRandomMatches(tournamentId, round);
            return { success: true, matchCount: matches.length };
        } catch (error) {
            console.error("Error generating matches:", error);
            return fail(500, { error: error.message });
        }
    },

    selectWinner: async ({ request }) => {
        const data = await request.formData();
        const matchId = parseInt(data.get("matchId"));
        const winnerId = parseInt(data.get("winnerId"));

        if (!matchId || !winnerId) {
            return fail(400, { error: "Match ID and Winner ID are required" });
        }

        try {
            await db.updateMatchWinner(matchId, winnerId);
            return { success: true };
        } catch (error) {
            console.error("Error updating match winner:", error);
            return fail(500, { error: error.message });
        }
    },

    randomWinner: async ({ request }) => {
        const data = await request.formData();
        const matchId = parseInt(data.get("matchId"));
        const player1Id = parseInt(data.get("player1Id"));
        const player2Id = parseInt(data.get("player2Id"));

        if (!matchId) {
            return fail(400, { error: "Match ID is required" });
        }

        try {
            // Randomly select one of the two players as winner
            const winnerId = Math.random() > 0.5 ? player1Id : player2Id;
            await db.updateMatchWinner(matchId, winnerId);
            return { success: true, winnerId };
        } catch (error) {
            console.error("Error setting random winner:", error);
            return fail(500, { error: error.message });
        }
    },
};
