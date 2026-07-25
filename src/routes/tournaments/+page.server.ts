import prisma from '$lib/server/prisma';
import { redirect } from '@sveltejs/kit';

export async function load({ locals }) {
	if (!locals.user) {
		throw redirect(302, '/login');
	}

	const tournaments = await prisma.tournament.findMany({
		where: {
			organizerId: locals.user.id
		},
		orderBy: {
			createdAt: 'desc'
		}
	});

	return {
		tournaments
	};
}