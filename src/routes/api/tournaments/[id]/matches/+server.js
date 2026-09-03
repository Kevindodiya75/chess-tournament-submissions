import { json, error } from '@sveltejs/kit';
import {
	getTournament,
	listTournamentPlayers,
	listMatches,
	generateRandomRound,
	updateTournament
} from '$lib/server/repo.js';

export function GET({ params }) {
	const tournament = getTournament(params.id);
	if (!tournament) error(404, 'Tournament not found');
	return json(listMatches(params.id));
}

export function POST({ params }) {
	const tournament = getTournament(params.id);
	if (!tournament) error(404, 'Tournament not found');

	const players = listTournamentPlayers(params.id);
	if (players.length < 2) {
		return json(
			{ error: 'A tournament needs at least 2 players to generate a round.' },
			{ status: 400 }
		);
	}

	const matches = generateRandomRound(params.id);

	if (tournament.status === 'pending') {
		updateTournament(params.id, {
			name: tournament.name,
			description: tournament.description,
			status: 'active'
		});
	}

	return json(matches, { status: 201 });
}
