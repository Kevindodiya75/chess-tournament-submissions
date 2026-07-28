import {
	addPlayerToTournament,
	generateRoundOne,
	getAvailablePlayers,
	getMatches,
	getTournament,
	playTournament,
	getRankings,
} from "$lib/server/tournamentPlayer.service";
import { updateTournament } from "$lib/server/tournament.service";
import { error } from "@sveltejs/kit";

export async function load({ params }: { params: { id: string } }) {
	const tournament = await getTournament(Number(params.id));

	if (!tournament) {
		throw error(404, "Tournament not found");
	}

	return {
		tournament,
		players: await getAvailablePlayers(),
		matches: await getMatches(Number(params.id)),
		rankings: await getRankings(Number(params.id))
	};
}

export const actions = {
	addPlayer: async ({ request, params }: {
		request: Request;
		params: { id: string };
	}) => {
		const data = await request.formData();

		await addPlayerToTournament(
			Number(params.id),
			Number(data.get("playerId"))
		);

		return {
			success: true
		};
	},

	generateMatches: async ({ params }: {
		params: { id: string };
	}) => {
		await generateRoundOne(Number(params.id));

		return {
			success: true
		};
	},

	play: async ({
		params
	}: {
		params: { id: string };
	}) => {
		await playTournament(Number(params.id));

		return {
			success: true
		};
	},

	updateTournament: async ({
		request,
		params
	}: {
		request: Request;
		params: { id: string };
	}) => {
		const data = await request.formData();

		await updateTournament(
			Number(params.id),
			String(data.get("title")),
			String(data.get("location")),
			new Date(String(data.get("date")))
		);

		return {
			success: true
		};
	}
};