import { test, describe } from 'node:test';
import assert from 'node:assert/strict';
import { generatePairings, decideMatchResult, pairKey, type PairingCandidate } from './match-engine.service.ts';

/** Returns values from a fixed queue in order — makes rng-dependent branches deterministic. */
function queueRng(values: number[]): () => number {
	let i = 0;
	return () => {
		if (i >= values.length) {
			throw new Error(`queueRng exhausted after ${values.length} calls`);
		}
		return values[i++];
	};
}

const players: PairingCandidate[] = [
	{ playerId: 'a', rating: 1800, points: 2 },
	{ playerId: 'b', rating: 1750, points: 2 },
	{ playerId: 'c', rating: 1600, points: 1 },
	{ playerId: 'd', rating: 1550, points: 1 },
	{ playerId: 'e', rating: 1400, points: 0.5 },
	{ playerId: 'f', rating: 1300, points: 0 },
	{ playerId: 'g', rating: 1200, points: 0 }
];

describe('pairKey', () => {
	test('is order-independent', () => {
		assert.equal(pairKey('a', 'b'), pairKey('b', 'a'));
	});

	test('differs for different pairs', () => {
		assert.notEqual(pairKey('a', 'b'), pairKey('a', 'c'));
	});
});

describe('generatePairings', () => {
	test('groups players by points, pairing similar-strength opponents first', () => {
		const { pairings, byePlayerId } = generatePairings(players, new Set(), new Set());

		// 7 players -> 3 pairings + 1 bye
		assert.equal(pairings.length, 3);
		assert.ok(byePlayerId);

		// the two 2-point players should face each other, not be split across score groups
		const topPairing = pairings.find((p) => p.whitePlayerId === 'a' || p.blackPlayerId === 'a');
		assert.ok(topPairing);
		assert.ok(
			(topPairing.whitePlayerId === 'a' && topPairing.blackPlayerId === 'b') ||
				(topPairing.whitePlayerId === 'b' && topPairing.blackPlayerId === 'a')
		);
	});

	test('gives the bye to the lowest-ranked player when no one has had one yet', () => {
		const { byePlayerId } = generatePairings(players, new Set(), new Set());
		assert.equal(byePlayerId, 'g');
	});

	test('rotates the bye away from a player who already had one', () => {
		const { byePlayerId } = generatePairings(players, new Set(), new Set(['g']));
		assert.notEqual(byePlayerId, 'g');
	});

	test('never repeats a pairing that history says already happened', () => {
		const round1 = generatePairings(players, new Set(), new Set());
		const history = new Set(round1.pairings.map((p) => pairKey(p.whitePlayerId, p.blackPlayerId)));
		const byeHistory = new Set(round1.byePlayerId ? [round1.byePlayerId] : []);

		const round2 = generatePairings(players, history, byeHistory);

		const repeats = round2.pairings.filter((p) => history.has(pairKey(p.whitePlayerId, p.blackPlayerId)));
		assert.equal(repeats.length, 0);
	});

	test('does not assign a bye when the player count is even', () => {
		const evenPlayers = players.slice(0, 6);
		const { byePlayerId } = generatePairings(evenPlayers, new Set(), new Set());
		assert.equal(byePlayerId, null);
	});

	test('falls back to a forced rematch instead of throwing when every pairing has already happened', () => {
		const small: PairingCandidate[] = [
			{ playerId: 'x', rating: 1500, points: 0 },
			{ playerId: 'y', rating: 1500, points: 0 }
		];
		// the only possible pairing has already occurred
		const history = new Set([pairKey('x', 'y')]);

		const { pairings } = generatePairings(small, history, new Set());

		assert.equal(pairings.length, 1);
		assert.ok(
			(pairings[0].whitePlayerId === 'x' && pairings[0].blackPlayerId === 'y') ||
				(pairings[0].whitePlayerId === 'y' && pairings[0].blackPlayerId === 'x')
		);
	});
});

describe('decideMatchResult', () => {
	test('returns DRAW when rng rolls below the draw threshold', () => {
		const result = decideMatchResult(1500, 1500, queueRng([0.1]));
		assert.equal(result, 'DRAW');
	});

	test('returns WHITE_WIN when white is heavily favored and the win-roll succeeds', () => {
		// first roll (0.9) skips the draw check (threshold is 0.2), second roll
		// (0.1) needs to fall under white's expected score to produce a white win
		const result = decideMatchResult(1900, 1300, queueRng([0.9, 0.1]));
		assert.equal(result, 'WHITE_WIN');
	});

	test('returns BLACK_WIN when the win-roll exceeds an even expected score', () => {
		// equal ratings -> expected score is exactly 0.5, so a 0.9 roll must lose
		const result = decideMatchResult(1500, 1500, queueRng([0.9, 0.9]));
		assert.equal(result, 'BLACK_WIN');
	});

	test('a large rating gap produces a lopsided but not guaranteed outcome over many trials', () => {
		const counts = { WHITE_WIN: 0, BLACK_WIN: 0, DRAW: 0 };
		const trials = 5000;
		for (let i = 0; i < trials; i++) {
			counts[decideMatchResult(1900, 1300)]++;
		}

		const whiteWinRate = counts.WHITE_WIN / trials;
		// expected ~78% at a 600 point gap; generous bounds to avoid flaky failures
		assert.ok(whiteWinRate > 0.6, `expected white win rate > 0.6, got ${whiteWinRate}`);
		assert.ok(whiteWinRate < 0.9, `expected white win rate < 0.9, got ${whiteWinRate}`);
		assert.ok(counts.BLACK_WIN > 0, 'lower-rated player should still win occasionally, not never');
	});
});
