import { json, error } from '@sveltejs/kit';
import {
	getTournament,
	getPlayer,
	listTournamentPlayers,
	addPlayerToTournament
} from '$lib/server/repo.js';

export function GET({ params }) {
	const tournament = getTournament(params.id);
	if (!tournament) error(404, 'Tournament not found');
	return json(listTournamentPlayers(params.id));
}

export async function POST({ params, request }) {
	const tournament = getTournament(params.id);
	if (!tournament) error(404, 'Tournament not found');

	const { playerId } = await request.json();
	const player = getPlayer(playerId);
	if (!player) return json({ error: 'Player not found.' }, { status: 400 });

	addPlayerToTournament(params.id, playerId);
	return json(listTournamentPlayers(params.id), { status: 201 });
}
