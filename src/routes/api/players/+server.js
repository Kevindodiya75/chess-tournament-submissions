import { json } from '@sveltejs/kit';
import { listPlayers, createPlayer } from '$lib/server/repo.js';

export function GET() {
	return json(listPlayers());
}

export async function POST({ request }) {
	const body = await request.json();
	const name = (body.name ?? '').trim();

	if (!name) {
		return json({ error: 'Player name is required.' }, { status: 400 });
	}

	const player = createPlayer({
		name,
		email: body.email?.trim() || null,
		rating: Number.isFinite(body.rating) ? body.rating : 1200
	});
	return json(player, { status: 201 });
}
