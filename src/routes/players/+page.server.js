import { getAllPlayers, createPlayer, updatePlayer, deletePlayer } from '$lib/server/queries/players.js';
import { fail } from '@sveltejs/kit';

/** @type {import('./$types').PageServerLoad} */
export async function load() {
	try {
		const players = getAllPlayers();
		return { players };
	} catch (error) {
		console.error('Error loading players:', error);
		return { players: [], error: 'Failed to load players' };
	}
}

/** @type {import('./$types').Actions} */
export const actions = {
	create: async ({ request }) => {
		const formData = await request.formData();
		const name = formData.get('name')?.toString().trim();
		const ratingStr = formData.get('rating')?.toString().trim();

		if (!name) {
			return fail(400, { createError: 'Player name is required.', name, rating: ratingStr });
		}

		let rating = 1200;
		if (ratingStr) {
			rating = parseInt(ratingStr, 10);
			if (isNaN(rating) || rating < 1) {
				return fail(400, { createError: 'Rating must be a positive integer.', name, rating: ratingStr });
			}
		}

		try {
			createPlayer({ name, rating });
			return { success: true };
		} catch (error) {
			console.error('Failed to create player:', error);
			return fail(500, { createError: 'Database error occurred. Could not add player.', name, rating: ratingStr });
		}
	},

	update: async ({ request }) => {
		const formData = await request.formData();
		const idStr = formData.get('id')?.toString().trim();
		const name = formData.get('name')?.toString().trim();
		const ratingStr = formData.get('rating')?.toString().trim();

		if (!idStr) {
			return fail(400, { updateError: 'Player ID is required for editing.' });
		}

		const id = parseInt(idStr, 10);
		if (isNaN(id)) {
			return fail(400, { updateError: 'Invalid Player ID.' });
		}

		if (!name) {
			return fail(400, { updateError: 'Player name is required.', id, name, rating: ratingStr });
		}

		let rating = 1200;
		if (ratingStr) {
			rating = parseInt(ratingStr, 10);
			if (isNaN(rating) || rating < 1) {
				return fail(400, { updateError: 'Rating must be a positive integer.', id, name, rating: ratingStr });
			}
		}

		try {
			updatePlayer(id, { name, rating });
			return { success: true };
		} catch (error) {
			console.error('Failed to update player:', error);
			return fail(500, { updateError: 'Database error occurred. Could not update player.', id, name, rating: ratingStr });
		}
	},

	delete: async ({ request }) => {
		const formData = await request.formData();
		const idStr = formData.get('id')?.toString().trim();

		if (!idStr) {
			return fail(400, { deleteError: 'Player ID is required.' });
		}

		const id = parseInt(idStr, 10);
		if (isNaN(id)) {
			return fail(400, { deleteError: 'Invalid Player ID.' });
		}

		try {
			deletePlayer(id);
			return { success: true };
		} catch (error) {
			console.error('Failed to delete player:', error);
			return fail(400, { deleteError: error.message || 'Could not delete player.' });
		}
	}
};
