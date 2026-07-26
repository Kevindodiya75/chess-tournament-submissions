import { test, describe } from 'node:test';
import assert from 'node:assert/strict';
import { rankStandings } from './ranking.service.ts';

describe('rankStandings', () => {
	test('ranks purely by points when ratings differ but points do not tie', () => {
		const entries = [
			{ id: 'a', points: 1, player: { rating: 1500 } },
			{ id: 'b', points: 3, player: { rating: 1200 } },
			{ id: 'c', points: 2, player: { rating: 1900 } }
		];

		const ranked = rankStandings(entries);

		assert.deepEqual(
			ranked.map((r) => r.id),
			['b', 'c', 'a']
		);
	});

	test('breaks a points tie using rating, higher rating ranks first', () => {
		const entries = [
			{ id: 'a', points: 2, player: { rating: 1500 } },
			{ id: 'd', points: 2, player: { rating: 1700 } }
		];

		const ranked = rankStandings(entries);

		assert.equal(ranked[0].id, 'd');
		assert.equal(ranked[0].rank, 1);
		assert.equal(ranked[1].id, 'a');
		assert.equal(ranked[1].rank, 2);
	});

	test('gives entries tied on both points and rating the same rank', () => {
		const entries = [
			{ id: 'a', points: 2, player: { rating: 1500 } },
			{ id: 'c', points: 2, player: { rating: 1500 } }
		];

		const ranked = rankStandings(entries);

		assert.equal(ranked[0].rank, ranked[1].rank);
	});

	test('rank numbers skip past ties instead of just incrementing (1, 1, 3 — not 1, 1, 2)', () => {
		const entries = [
			{ id: 'a', points: 2, player: { rating: 1500 } },
			{ id: 'b', points: 3, player: { rating: 1600 } },
			{ id: 'c', points: 2, player: { rating: 1500 } }, // exact tie with 'a'
			{ id: 'd', points: 2, player: { rating: 1700 } }, // same points, higher rating
			{ id: 'e', points: 0, player: { rating: 1900 } }
		];

		const ranked = rankStandings(entries);

		assert.deepEqual(
			ranked.map((r) => ({ id: r.id, rank: r.rank })),
			[
				{ id: 'b', rank: 1 },
				{ id: 'd', rank: 2 },
				{ id: 'a', rank: 3 },
				{ id: 'c', rank: 3 },
				{ id: 'e', rank: 5 }
			]
		);
	});

	test('preserves extra fields from the input alongside the added rank', () => {
		const entries = [{ id: 'a', playerId: 'p1', points: 1, player: { name: 'Alice', rating: 1500 } }];

		const [ranked] = rankStandings(entries);

		assert.equal(ranked.playerId, 'p1');
		assert.equal(ranked.player.name, 'Alice');
		assert.equal(ranked.rank, 1);
	});

	test('handles an empty list without error', () => {
		assert.deepEqual(rankStandings([]), []);
	});
});
