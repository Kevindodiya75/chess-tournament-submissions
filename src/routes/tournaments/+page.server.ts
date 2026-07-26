import { fail } from '@sveltejs/kit';
import type { PageServerLoad, Actions } from './$types';
import { tournamentSchema } from '$lib/validation/tournament.schema';
import { listTournaments, createTournament, deleteTournament } from '$lib/server/services/tournament.service';

export const load: PageServerLoad = async () => {
	const tournaments = await listTournaments();
	return { tournaments };
};

export const actions: Actions = {
	create: async ({ request }) => {
		const formData = await request.formData();
		const raw = Object.fromEntries(formData);

		const result = tournamentSchema.safeParse(raw);
		if (!result.success) {
			return fail(400, {
				errors: result.error.flatten().fieldErrors,
				values: raw
			});
		}

		const tournament = await createTournament(result.data);
		return { success: true, tournamentId: tournament.id };
	},

	delete: async ({ request }) => {
		const formData = await request.formData();
		const id = formData.get('id');

		if (typeof id !== 'string') {
			return fail(400, { message: 'Missing tournament id' });
		}

		await deleteTournament(id);
		return { success: true };
	}
};
