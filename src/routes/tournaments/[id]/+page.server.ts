import { error, fail } from '@sveltejs/kit';
import type { PageServerLoad, Actions } from './$types';
import {
	getTournamentDetail,
	getAvailablePlayers,
	addPlayerToTournament,
	removePlayerFromTournament,
	TournamentPlayerHasMatchesError
} from '$lib/server/services/tournament.service';
import { generateRound, TournamentNotReadyError } from '$lib/server/services/round.service';
import { rankStandings } from '$lib/server/services/ranking.service';

export const load: PageServerLoad = async ({ params }) => {
	const tournament = await getTournamentDetail(params.id);
	if (!tournament) {
		error(404, 'Tournament not found');
	}

	const availablePlayers = await getAvailablePlayers(params.id);
	const standings = rankStandings(tournament.participants);

	return { tournament, availablePlayers, standings };
};

export const actions: Actions = {
	addPlayer: async ({ request, params }) => {
		const formData = await request.formData();
		const playerId = formData.get('playerId');

		if (typeof playerId !== 'string') {
			return fail(400, { message: 'Missing player id' });
		}

		await addPlayerToTournament(params.id, playerId);
		return { success: true };
	},

	removePlayer: async ({ request, params }) => {
		const formData = await request.formData();
		const playerId = formData.get('playerId');

		if (typeof playerId !== 'string') {
			return fail(400, { message: 'Missing player id' });
		}

		try {
			await removePlayerFromTournament(params.id, playerId);
		} catch (err) {
			if (err instanceof TournamentPlayerHasMatchesError) {
				return fail(409, { message: err.message });
			}
			throw err;
		}

		return { success: true };
	},

	generateRound: async ({ params }) => {
		try {
			const result = await generateRound(params.id);
			return { success: true, ...result };
		} catch (err) {
			if (err instanceof TournamentNotReadyError) {
				return fail(400, { message: err.message });
			}
			throw err;
		}
	}
};
