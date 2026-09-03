import { listTournaments } from '$lib/server/repo.js';

export function load() {
	return { tournaments: listTournaments() };
}
