import { initializeDatabase } from "$lib/db.js";

// Initialize database on server startup
await initializeDatabase();

export async function load() {
    return {
        title: "Chess Tournament Management System",
    };
}
