import { listPlayers } from '$lib/server/repo.js';

export function load() {
	return { players: listPlayers() };
}
