import { error, fail, redirect } from '@sveltejs/kit';
import type { PageServerLoad, Actions } from './$types';
import { playerSchema } from '$lib/validation/player.schema';
import { getPlayerById, updatePlayer } from '$lib/server/services/player.service';

export const load: PageServerLoad = async ({ params }) => {
	const player = await getPlayerById(params.id);
	if (!player) {
		error(404, 'Player not found');
	}
	return { player };
};

export const actions: Actions = {
	default: async ({ request, params }) => {
		const formData = await request.formData();
		const raw = Object.fromEntries(formData);

		const result = playerSchema.safeParse(raw);
		if (!result.success) {
			return fail(400, {
				errors: result.error.flatten().fieldErrors,
				values: raw
			});
		}

		await updatePlayer(params.id, result.data);
		redirect(303, '/players');
	}
};
