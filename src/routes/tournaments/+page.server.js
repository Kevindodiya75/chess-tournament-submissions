import * as db from "$lib/db.js";
import { fail } from "@sveltejs/kit";

export async function load() {
    try {
        const tournaments = await db.getTournaments();
        const tournamentDetails = await Promise.all(
            tournaments.map(async (tournament) => {
                const players = await db.getTournamentPlayers(tournament.id);
                const matches = await db.getTournamentMatches(tournament.id);
                return {
                    ...tournament,
                    playerCount: players.length,
                    matchCount: matches.length,
                };
            })
        );
        return { tournaments: tournamentDetails };
    } catch (error) {
        console.error("Error loading tournaments:", error);
        return { tournaments: [], error: error.message };
    }
}

export const actions = {
    create: async ({ request }) => {
        const data = await request.formData();
        const name = data.get("name");
        const description = data.get("description");

        if (!name || !name.trim()) {
            return fail(400, { name, description, error: "Tournament name is required" });
        }

        try {
            const tournament = await db.createTournament(name.trim(), description?.trim() || null);
            return { success: true, tournamentId: tournament.id };
        } catch (error) {
            console.error("Error creating tournament:", error);
            return fail(500, { name, description, error: error.message });
        }
    },

    update: async ({ request }) => {
        const data = await request.formData();
        const id = parseInt(data.get("id"));
        const name = data.get("name");
        const description = data.get("description");

        if (!name || !name.trim()) {
            return fail(400, { id, name, description, error: "Tournament name is required" });
        }

        try {
            await db.updateTournament(id, name.trim(), description?.trim() || null);
            return { success: true };
        } catch (error) {
            console.error("Error updating tournament:", error);
            return fail(500, { id, name, description, error: error.message });
        }
    },

    delete: async ({ request }) => {
        const data = await request.formData();
        const id = parseInt(data.get("id"));

        try {
            await db.deleteTournament(id);
            return { success: true };
        } catch (error) {
            console.error("Error deleting tournament:", error);
            return fail(500, { id, error: error.message });
        }
    },

    addPlayer: async ({ request }) => {
        const data = await request.formData();
        const tournamentId = parseInt(data.get("tournamentId"));
        const playerId = parseInt(data.get("playerId"));

        try {
            await db.addPlayerToTournament(tournamentId, playerId);
            return { success: true };
        } catch (error) {
            console.error("Error adding player to tournament:", error);
            if (error.message.includes("duplicate key")) {
                return fail(400, { tournamentId, playerId, error: "Player already in tournament" });
            }
            return fail(500, { tournamentId, playerId, error: error.message });
        }
    },

    removePlayer: async ({ request }) => {
        const data = await request.formData();
        const tournamentId = parseInt(data.get("tournamentId"));
        const playerId = parseInt(data.get("playerId"));

        try {
            await db.removePlayerFromTournament(tournamentId, playerId);
            return { success: true };
        } catch (error) {
            console.error("Error removing player from tournament:", error);
            return fail(500, { tournamentId, playerId, error: error.message });
        }
    },

    start: async ({ request }) => {
        const data = await request.formData();
        const id = parseInt(data.get("id"));

        try {
            await db.startTournament(id);
            return { success: true };
        } catch (error) {
            console.error("Error starting tournament:", error);
            return fail(500, { id, error: error.message });
        }
    },

    complete: async ({ request }) => {
        const data = await request.formData();
        const id = parseInt(data.get("id"));

        try {
            await db.completeTournament(id);
            return { success: true };
        } catch (error) {
            console.error("Error completing tournament:", error);
            return fail(500, { id, error: error.message });
        }
    },
};
