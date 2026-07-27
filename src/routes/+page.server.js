import db from '$lib/server/db.js';

/** @type {import('./$types').PageServerLoad} */
export async function load() {
	try {
		// Calculate stats
		const playersCount = db.prepare('SELECT COUNT(*) as count FROM players').get().count;
		const tournamentsCount = db.prepare('SELECT COUNT(*) as count FROM tournaments').get().count;
		const ongoingCount = db.prepare("SELECT COUNT(*) as count FROM tournaments WHERE status = 'ongoing'").get().count;
		const completedCount = db.prepare("SELECT COUNT(*) as count FROM tournaments WHERE status = 'completed'").get().count;

		// Fetch top 5 players (Global Rankings)
		const topPlayers = db.prepare('SELECT * FROM players ORDER BY rating DESC LIMIT 5').all();

		// Fetch recent tournaments
		const recentTournaments = db.prepare(`
			SELECT t.*, 
				(SELECT COUNT(*) FROM tournament_players tp WHERE tp.tournament_id = t.id) as player_count
			FROM tournaments t
			ORDER BY t.created_at DESC
			LIMIT 3
		`).all();

		return {
			stats: {
				playersCount,
				tournamentsCount,
				ongoingCount,
				completedCount
			},
			topPlayers,
			recentTournaments
		};
	} catch (error) {
		console.error('Error loading dashboard data:', error);
		return {
			stats: { playersCount: 0, tournamentsCount: 0, ongoingCount: 0, completedCount: 0 },
			topPlayers: [],
			recentTournaments: []
		};
	}
}
