import { persisted } from '$lib/utils/persisted.js';
import { makeId } from '$lib/utils/id.js';

export const tournaments = persisted('ctm.tournaments', []);

export function addTournament({ name, location, startDate, endDate, description }) {
	tournaments.update((list) => [
		...list,
		{
			id: makeId('tourney'),
			name: name.trim(),
			location: location.trim(),
			startDate,
			endDate,
			description: description?.trim() ?? '',
			playerIds: [],
			createdAt: new Date().toISOString()
		}
	]);
}

export function updateTournament(id, changes) {
	tournaments.update((list) => list.map((t) => (t.id === id ? { ...t, ...changes } : t)));
}

export function removeTournament(id) {
	tournaments.update((list) => list.filter((t) => t.id !== id));
}

export function registerPlayer(tournamentId, playerId) {
	tournaments.update((list) =>
		list.map((t) => {
			if (t.id !== tournamentId) return t;
			if (t.playerIds.includes(playerId)) return t;
			return { ...t, playerIds: [...t.playerIds, playerId] };
		})
	);
}

export function unregisterPlayer(tournamentId, playerId) {
	tournaments.update((list) =>
		list.map((t) => (t.id === tournamentId ? { ...t, playerIds: t.playerIds.filter((id) => id !== playerId) } : t))
	);
}
