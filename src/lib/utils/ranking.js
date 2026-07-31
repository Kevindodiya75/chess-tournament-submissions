// Builds a leaderboard from players + match history.
// Pass a tournamentId to scope the ranking to a single tournament, or leave it
// out for an overall leaderboard across everything ever played.
export function buildRankings(players, matches, tournamentId = null) {
	const scoped = tournamentId ? matches.filter((match) => match.tournamentId === tournamentId) : matches;

	const wins = new Map();
	const losses = new Map();
	const played = new Map();

	for (const player of players) {
		wins.set(player.id, 0);
		losses.set(player.id, 0);
		played.set(player.id, 0);
	}

	for (const match of scoped) {
		if (match.isBye) continue;

		played.set(match.player1Id, (played.get(match.player1Id) || 0) + 1);
		played.set(match.player2Id, (played.get(match.player2Id) || 0) + 1);

		if (!match.winnerId) continue;

		wins.set(match.winnerId, (wins.get(match.winnerId) || 0) + 1);
		if (match.loserId) {
			losses.set(match.loserId, (losses.get(match.loserId) || 0) + 1);
		}
	}

	const relevantPlayerIds = tournamentId
		? players.filter((player) => played.has(player.id) && played.get(player.id) > 0).map((p) => p.id)
		: players.map((p) => p.id);

	const rows = players
		.filter((player) => relevantPlayerIds.includes(player.id))
		.map((player) => ({
			player,
			wins: wins.get(player.id) || 0,
			losses: losses.get(player.id) || 0,
			matchesPlayed: played.get(player.id) || 0
		}))
		.sort((a, b) => {
			if (b.wins !== a.wins) return b.wins - a.wins;
			if (b.player.rating !== a.player.rating) return b.player.rating - a.player.rating;
			return a.player.name.localeCompare(b.player.name);
		});

	return rows;
}

export function podium(rankings) {
	return {
		first: rankings[0] ?? null,
		second: rankings[1] ?? null,
		third: rankings[2] ?? null
	};
}
