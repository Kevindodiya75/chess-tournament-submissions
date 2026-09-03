import { json } from '@sveltejs/kit';
import { listTournaments, createTournament } from '$lib/server/repo.js';

export function GET() {
	return json(listTournaments());
}

export async function POST({ request }) {
	const body = await request.json();
	const name = (body.name ?? '').trim();

	if (!name) {
		return json({ error: 'Tournament name is required.' }, { status: 400 });
	}

	const tournament = createTournament({ name, description: body.description?.trim() || null });
	return json(tournament, { status: 201 });
}
