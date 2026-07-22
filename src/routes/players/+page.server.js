import * as db from "$lib/db.js";
import { fail, redirect } from "@sveltejs/kit";

export async function load() {
    try {
        const players = await db.getPlayers();
        return { players };
    } catch (error) {
        console.error("Error loading players:", error);
        return { players: [], error: error.message };
    }
}

export const actions = {
    create: async ({ request }) => {
        const data = await request.formData();
        const name = data.get("name");
        const email = data.get("email");

        if (!name || !name.trim()) {
            return fail(400, { name, email, error: "Player name is required" });
        }

        try {
            await db.createPlayer(name.trim(), email?.trim() || null);
            return { success: true };
        } catch (error) {
            console.error("Error creating player:", error);
            if (error.message.includes("duplicate key")) {
                return fail(400, { name, email, error: "Player name already exists" });
            }
            return fail(500, { name, email, error: error.message });
        }
    },

    update: async ({ request }) => {
        const data = await request.formData();
        const id = parseInt(data.get("id"));
        const name = data.get("name");
        const email = data.get("email");

        if (!name || !name.trim()) {
            return fail(400, { id, name, email, error: "Player name is required" });
        }

        try {
            await db.updatePlayer(id, name.trim(), email?.trim() || null);
            return { success: true };
        } catch (error) {
            console.error("Error updating player:", error);
            return fail(500, { id, name, email, error: error.message });
        }
    },

    delete: async ({ request }) => {
        const data = await request.formData();
        const id = parseInt(data.get("id"));

        try {
            await db.deletePlayer(id);
            return { success: true };
        } catch (error) {
            console.error("Error deleting player:", error);
            return fail(500, { id, error: error.message });
        }
    },
};
