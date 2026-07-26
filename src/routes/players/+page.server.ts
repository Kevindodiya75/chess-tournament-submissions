import { fail } from '@sveltejs/kit';
import type { PageServerLoad, Actions } from './$types';
import { playerSchema } from '$lib/validation/player.schema';
import {
	listPlayers,
	createPlayer,
	deletePlayer,
	PlayerHasHistoryError
} from '$lib/server/services/player.service';

export const load: PageServerLoad = async () => {
	const players = await listPlayers();
	return { players };
};

export const actions: Actions = {
	create: async ({ request }) => {
		const formData = await request.formData();
		const raw = Object.fromEntries(formData);

		const result = playerSchema.safeParse(raw);
		if (!result.success) {
			return fail(400, {
				errors: result.error.flatten().fieldErrors,
				values: raw
			});
		}

		await createPlayer(result.data);
		return { success: true };
	},

	delete: async ({ request }) => {
		const formData = await request.formData();
		const id = formData.get('id');

		if (typeof id !== 'string') {
			return fail(400, { message: 'Missing player id' });
		}

		try {
			await deletePlayer(id);
		} catch (err) {
			if (err instanceof PlayerHasHistoryError) {
				return fail(409, { message: err.message });
			}
			throw err;
		}

		return { success: true };
	}
};
