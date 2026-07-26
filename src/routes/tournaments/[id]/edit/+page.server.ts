import { error, fail, redirect } from '@sveltejs/kit';
import type { PageServerLoad, Actions } from './$types';
import { tournamentUpdateSchema } from '$lib/validation/tournament.schema';
import { getTournamentDetail, updateTournament } from '$lib/server/services/tournament.service';

export const load: PageServerLoad = async ({ params }) => {
	const tournament = await getTournamentDetail(params.id);
	if (!tournament) {
		error(404, 'Tournament not found');
	}
	return { tournament };
};

export const actions: Actions = {
	default: async ({ request, params }) => {
		const formData = await request.formData();
		const raw = Object.fromEntries(formData);

		const result = tournamentUpdateSchema.safeParse(raw);
		if (!result.success) {
			return fail(400, {
				errors: result.error.flatten().fieldErrors,
				values: raw
			});
		}

		await updateTournament(params.id, result.data);
		redirect(303, `/tournaments/${params.id}`);
	}
};
