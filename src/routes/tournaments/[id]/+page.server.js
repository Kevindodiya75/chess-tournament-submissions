import { 
	getTournamentById, 
	getTournamentPlayers, 
	getPlayersNotInTournament,
	addPlayerToTournament,
	removePlayerFromTournament
} from '$lib/server/queries/tournaments.js';
import { 
	getTournamentMatches, 
	generateRoundMatches, 
	completeTournament 
} from '$lib/server/queries/matches.js';
import { error, fail } from '@sveltejs/kit';

/** @type {import('./$types').PageServerLoad} */
export async function load({ params }) {
	const tournamentId = parseInt(params.id, 10);
	if (isNaN(tournamentId)) {
		throw error(400, 'Invalid Tournament ID');
	}

	const tournament = getTournamentById(tournamentId);
	if (!tournament) {
		throw error(404, 'Tournament not found');
	}

	const enrolledPlayers = getTournamentPlayers(tournamentId);
	const availablePlayers = getPlayersNotInTournament(tournamentId);
	const matches = getTournamentMatches(tournamentId);

	// Group matches by round
	const matchesByRound = {};
	matches.forEach(match => {
		if (!matchesByRound[match.round]) {
			matchesByRound[match.round] = [];
		}
		matchesByRound[match.round].push(match);
	});

	return {
		tournament,
		enrolledPlayers,
		availablePlayers,
		matchesByRound,
		// We'll also return matches raw just in case
		matches
	};
}

/** @type {import('./$types').Actions} */
export const actions = {
	enroll: async ({ params, request }) => {
		const tournamentId = parseInt(params.id, 10);
		if (isNaN(tournamentId)) return fail(400, { error: 'Invalid Tournament ID' });

		const formData = await request.formData();
		const playerIdStr = formData.get('playerId')?.toString();
		if (!playerIdStr) return fail(400, { error: 'Player ID is required for enrollment' });

		const playerId = parseInt(playerIdStr, 10);
		if (isNaN(playerId)) return fail(400, { error: 'Invalid Player ID' });

		try {
			addPlayerToTournament(tournamentId, playerId);
			return { success: true };
		} catch (err) {
			return fail(400, { error: err.message || 'Failed to enroll player' });
		}
	},

	disenroll: async ({ params, request }) => {
		const tournamentId = parseInt(params.id, 10);
		if (isNaN(tournamentId)) return fail(400, { error: 'Invalid Tournament ID' });

		const formData = await request.formData();
		const playerIdStr = formData.get('playerId')?.toString();
		if (!playerIdStr) return fail(400, { error: 'Player ID is required' });

		const playerId = parseInt(playerIdStr, 10);
		if (isNaN(playerId)) return fail(400, { error: 'Invalid Player ID' });

		try {
			removePlayerFromTournament(tournamentId, playerId);
			return { success: true };
		} catch (err) {
			return fail(400, { error: err.message || 'Failed to remove player' });
		}
	},

	playRound: async ({ params }) => {
		const tournamentId = parseInt(params.id, 10);
		if (isNaN(tournamentId)) return fail(400, { error: 'Invalid Tournament ID' });

		try {
			const nextRound = generateRoundMatches(tournamentId);
			return { success: true, playedRound: nextRound };
		} catch (err) {
			return fail(400, { playError: err.message || 'Failed to play round' });
		}
	},

	complete: async ({ params }) => {
		const tournamentId = parseInt(params.id, 10);
		if (isNaN(tournamentId)) return fail(400, { error: 'Invalid Tournament ID' });

		try {
			completeTournament(tournamentId);
			return { success: true };
		} catch (err) {
			return fail(400, { error: err.message || 'Failed to complete tournament' });
		}
	}
};
