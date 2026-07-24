import { writable } from 'svelte/store';

const KEY = 'ct_matches';

const load = () => {
	try { return JSON.parse(localStorage.getItem(KEY)) || []; }
	catch { return []; }
};

const save = (data) => {
	localStorage.setItem(KEY, JSON.stringify(data));
	return data;
};

function createStore() {
	const { subscribe, update } = writable(load());

	return {
		subscribe,

		// pairs is an array of [p1Id, p2Id] tuples
		addRound(tournamentId, round, pairs) {
			update(list => save([
				...list,
				...pairs.map(([p1, p2]) => ({
					id: crypto.randomUUID(),
					tournamentId,
					round,
					player1Id: p1,
					player2Id: p2,
					winnerId: null,
					playedAt: null
				}))
			]));
		},

		setWinner(matchId, winnerId) {
			update(list => save(list.map(m =>
				m.id === matchId ? { ...m, winnerId, playedAt: new Date().toISOString() } : m
			)));
		},

		clearTournament(tournamentId) {
			update(list => save(list.filter(m => m.tournamentId !== tournamentId)));
		}
	};
}

export const matches = createStore();
