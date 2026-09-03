import { error } from '@sveltejs/kit';
import {
	getTournament,
	listPlayers,
	listTournamentPlayers,
	listMatches,
	getStandings
} from '$lib/server/repo.js';

export function load({ params }) {
	const tournament = getTournament(params.id);
	if (!tournament) error(404, 'Tournament not found');

	const tournamentPlayers = listTournamentPlayers(params.id);
	const tournamentPlayerIds = new Set(tournamentPlayers.map((p) => p.id));

	return {
		tournament,
		tournamentPlayers,
		availablePlayers: listPlayers().filter((p) => !tournamentPlayerIds.has(p.id)),
		matches: listMatches(params.id),
		standings: getStandings(params.id)
	};
}
