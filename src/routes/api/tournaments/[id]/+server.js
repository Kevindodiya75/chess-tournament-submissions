import { json, error } from '@sveltejs/kit';
import { getTournament, updateTournament, deleteTournament } from '$lib/server/repo.js';

export function GET({ params }) {
	const tournament = getTournament(params.id);
	if (!tournament) error(404, 'Tournament not found');
	return json(tournament);
}

export async function PUT({ params, request }) {
	const existing = getTournament(params.id);
	if (!existing) error(404, 'Tournament not found');

	const body = await request.json();
	const name = (body.name ?? '').trim();
	if (!name) {
		return json({ error: 'Tournament name is required.' }, { status: 400 });
	}

	const tournament = updateTournament(params.id, {
		name,
		description: body.description?.trim() || null,
		status: body.status ?? existing.status
	});
	return json(tournament);
}

export function DELETE({ params }) {
	const existing = getTournament(params.id);
	if (!existing) error(404, 'Tournament not found');
	deleteTournament(params.id);
	return json({ success: true });
}
