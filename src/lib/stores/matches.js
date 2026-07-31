import { persisted } from '$lib/utils/persisted.js';
import { makeId } from '$lib/utils/id.js';
import { shuffle } from '$lib/utils/shuffle.js';

export const matches = persisted('ctm.matches', []);

function currentRoundFor(tournamentId, list) {
	const played = list.filter((m) => m.tournamentId === tournamentId);
	if (played.length === 0) return 1;
	return Math.max(...played.map((m) => m.round)) + 1;
}

// Shuffles the roster and pairs players up sequentially. Whoever is left
// over when the count is odd gets a bye for the round.
export function generateMatches(tournamentId, playerIds) {
	const shuffled = shuffle(playerIds);
	const round = currentRoundFor(tournamentId, getSnapshot());
	const created = [];

	for (let i = 0; i < shuffled.length; i += 2) {
		const player1Id = shuffled[i];
		const player2Id = shuffled[i + 1] ?? null;

		created.push({
			id: makeId('match'),
			tournamentId,
			round,
			player1Id,
			player2Id,
			isBye: player2Id === null,
			winnerId: player2Id === null ? player1Id : null,
			loserId: null,
			playedAt: null
		});
	}

	matches.update((list) => [...list, ...created]);
	return created;
}

function getSnapshot() {
	let snapshot = [];
	matches.subscribe((list) => (snapshot = list))();
	return snapshot;
}

// Randomly decides a winner for a match that hasn't been played yet.
export function playMatch(matchId) {
	matches.update((list) =>
		list.map((match) => {
			if (match.id !== matchId || match.isBye || match.winnerId) return match;

			const winnerId = Math.random() < 0.5 ? match.player1Id : match.player2Id;
			const loserId = winnerId === match.player1Id ? match.player2Id : match.player1Id;

			return { ...match, winnerId, loserId, playedAt: new Date().toISOString() };
		})
	);
}

export function playAllPending(tournamentId) {
	matches.update((list) =>
		list.map((match) => {
			if (match.tournamentId !== tournamentId || match.isBye || match.winnerId) return match;

			const winnerId = Math.random() < 0.5 ? match.player1Id : match.player2Id;
			const loserId = winnerId === match.player1Id ? match.player2Id : match.player1Id;

			return { ...match, winnerId, loserId, playedAt: new Date().toISOString() };
		})
	);
}

export function clearMatchesForTournament(tournamentId) {
	matches.update((list) => list.filter((match) => match.tournamentId !== tournamentId));
}
