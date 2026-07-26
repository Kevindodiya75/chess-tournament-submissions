type Standable = {
	points: number;
	player: { rating: number };
};

/**
 * Standard competition ranking (1, 1, 3 — not 1, 1, 2): entries tied on
 * both points and rating share a rank, and the next distinct entry skips
 * ahead to its true position rather than just incrementing by one.
 */
export function rankStandings<T extends Standable>(entries: T[]): (T & { rank: number })[] {
	const sorted = [...entries].sort(
		(a, b) => b.points - a.points || b.player.rating - a.player.rating
	);

	const ranked: (T & { rank: number })[] = [];

	sorted.forEach((entry, index) => {
		const previous = sorted[index - 1];
		const isTiedWithPrevious =
			previous && previous.points === entry.points && previous.player.rating === entry.player.rating;

		const rank = isTiedWithPrevious ? ranked[index - 1].rank : index + 1;
		ranked.push({ ...entry, rank });
	});

	return ranked;
}
