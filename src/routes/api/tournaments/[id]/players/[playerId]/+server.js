import { json, error } from '@sveltejs/kit';
import { getTournament, removePlayerFromTournament } from '$lib/server/repo.js';

export function DELETE({ params }) {
	const tournament = getTournament(params.id);
	if (!tournament) error(404, 'Tournament not found');
	removePlayerFromTournament(params.id, params.playerId);
	return json({ success: true });
}
