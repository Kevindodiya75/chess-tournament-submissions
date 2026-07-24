export function calculateRankings(playerIds, matches) {
	const scores = Object.fromEntries(
		playerIds.map(id => [id, { playerId: id, wins: 0, losses: 0 }])
	);

	for (const m of matches) {
		if (!m.winnerId) continue;
		const loser = m.player1Id === m.winnerId ? m.player2Id : m.player1Id;
		if (scores[m.winnerId]) scores[m.winnerId].wins++;
		if (scores[loser]) scores[loser].losses++;
	}

	return Object.values(scores).sort((a, b) => b.wins - a.wins || a.losses - b.losses);
}

export function getPodium(rankings) {
	return {
		gold:   rankings[0] ?? null,
		silver: rankings[1] ?? null,
		bronze: rankings[2] ?? null
	};
}
