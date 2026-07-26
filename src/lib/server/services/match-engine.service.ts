import { shuffle } from '../../utils/shuffle.ts';

export type PairingCandidate = {
	playerId: string;
	rating: number;
	points: number;
};

export type Pairing = {
	whitePlayerId: string;
	blackPlayerId: string;
	whiteRating: number;
	blackRating: number;
};

export type MatchResult = 'WHITE_WIN' | 'BLACK_WIN' | 'DRAW';

const DRAW_PROBABILITY = 0.2;

/** Order-independent key for "have these two players already faced each other". */
export function pairKey(playerIdA: string, playerIdB: string): string {
	return [playerIdA, playerIdB].sort().join('|');
}

/**
 * Pairs players for one round using a simplified Swiss heuristic:
 * sort by (points desc, rating desc), then greedily pair each player with
 * the next player down the list they haven't already faced. This is not a
 * full FIDE Dutch-system implementation (no color balancing, no optimal
 * bipartite matching across score groups) — it's a pragmatic approximation
 * that gets the two properties that actually matter here: similar-strength
 * opponents, and no repeat pairings under normal conditions.
 */
export function generatePairings(
	participants: PairingCandidate[],
	playedPairs: Set<string>,
	playersWithPastBye: Set<string>,
	rng: () => number = Math.random
): { pairings: Pairing[]; byePlayerId: string | null } {
	// shuffle first so players tied on both points and rating pair up in a
	// random order each time, rather than the same order every round
	const shuffled = shuffle(participants, rng);
	const sorted = [...shuffled].sort((a, b) => b.points - a.points || b.rating - a.rating);

	let byePlayerId: string | null = null;
	let pool = sorted;

	if (pool.length % 2 !== 0) {
		// give the bye to the lowest-ranked player who hasn't had one yet;
		// if everyone already has, just take the last-ranked player again
		let byeIndex = pool.length - 1;
		while (byeIndex >= 0 && playersWithPastBye.has(pool[byeIndex].playerId)) {
			byeIndex--;
		}
		if (byeIndex < 0) byeIndex = pool.length - 1;

		byePlayerId = pool[byeIndex].playerId;
		pool = [...pool.slice(0, byeIndex), ...pool.slice(byeIndex + 1)];
	}

	const unpaired = [...pool];
	const pairings: Pairing[] = [];

	while (unpaired.length > 0) {
		const player = unpaired.shift()!;

		let opponentIndex = unpaired.findIndex((o) => !playedPairs.has(pairKey(player.playerId, o.playerId)));
		if (opponentIndex === -1) {
			// everyone left has already played this player — forced rematch,
			// better than crashing on a small/late-round tournament
			opponentIndex = 0;
		}

		const opponent = unpaired.splice(opponentIndex, 1)[0];
		pairings.push({
			whitePlayerId: player.playerId,
			blackPlayerId: opponent.playerId,
			whiteRating: player.rating,
			blackRating: opponent.rating
		});
	}

	return { pairings, byePlayerId };
}

/**
 * Decides a match result using the Elo expected-score formula so a higher
 * rated player is genuinely more likely to win, not just cosmetically favored.
 */
export function decideMatchResult(
	whiteRating: number,
	blackRating: number,
	rng: () => number = Math.random
): MatchResult {
	if (rng() < DRAW_PROBABILITY) {
		return 'DRAW';
	}

	const expectedWhiteScore = 1 / (1 + Math.pow(10, (blackRating - whiteRating) / 400));
	return rng() < expectedWhiteScore ? 'WHITE_WIN' : 'BLACK_WIN';
}
