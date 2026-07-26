import { getAllTournaments, createTournament, deleteTournament } from '$lib/server/queries/tournaments.js';
import { fail } from '@sveltejs/kit';

/** @type {import('./$types').PageServerLoad} */
export async function load() {
	try {
		const tournaments = getAllTournaments();
		return { tournaments };
	} catch (error) {
		console.error('Error loading tournaments:', error);
		return { tournaments: [], error: 'Failed to load tournaments' };
	}
}

/** @type {import('./$types').Actions} */
export const actions = {
	create: async ({ request }) => {
		const formData = await request.formData();
		const name = formData.get('name')?.toString().trim();

		if (!name) {
			return fail(400, { createError: 'Tournament name is required.', name });
		}

		try {
			createTournament({ name });
			return { success: true };
		} catch (error) {
			console.error('Failed to create tournament:', error);
			return fail(500, { createError: 'Database error occurred. Could not create tournament.', name });
		}
	},

	delete: async ({ request }) => {
		const formData = await request.formData();
		const idStr = formData.get('id')?.toString().trim();

		if (!idStr) {
			return fail(400, { deleteError: 'Tournament ID is required.' });
		}

		const id = parseInt(idStr, 10);
		if (isNaN(id)) {
			return fail(400, { deleteError: 'Invalid Tournament ID.' });
		}

		try {
			deleteTournament(id);
			return { success: true };
		} catch (error) {
			console.error('Failed to delete tournament:', error);
			return fail(500, { deleteError: 'Could not delete tournament.' });
		}
	}
};
