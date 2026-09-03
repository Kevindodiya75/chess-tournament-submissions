import { json, error } from '@sveltejs/kit';
import { getPlayer, updatePlayer, deletePlayer } from '$lib/server/repo.js';

export function GET({ params }) {
	const player = getPlayer(params.id);
	if (!player) error(404, 'Player not found');
	return json(player);
}

export async function PUT({ params, request }) {
	const existing = getPlayer(params.id);
	if (!existing) error(404, 'Player not found');

	const body = await request.json();
	const name = (body.name ?? '').trim();
	if (!name) {
		return json({ error: 'Player name is required.' }, { status: 400 });
	}

	const player = updatePlayer(params.id, {
		name,
		email: body.email?.trim() || null,
		rating: Number.isFinite(body.rating) ? body.rating : 1200
	});
	return json(player);
}

export function DELETE({ params }) {
	const existing = getPlayer(params.id);
	if (!existing) error(404, 'Player not found');
	deletePlayer(params.id);
	return json({ success: true });
}
