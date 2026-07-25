import prisma from '$lib/server/prisma';
import { redirect } from '@sveltejs/kit';

export async function load({ locals }) {
	const user = locals.user;

	// Block organizer from accessing registrations page
	if (user?.role === 'ORGANIZER') {
		throw redirect(302, '/organizer');
	}

	const tournaments = await prisma.tournament.findMany({
		orderBy: {
			startDate: 'asc'
		}
	});

	// Fetch all players (for Admin registration)
	const players = await prisma.user.findMany({
		where: {
			role: 'PLAYER'
		},
		orderBy: {
			name: 'asc'
		}
	});

	let registrations;

	if (user?.role === 'ADMIN') {
		// Admin sees all registrations
		registrations = await prisma.registration.findMany({
			include: {
				user: true,
				tournament: true
			},
			orderBy: {
				createdAt: 'desc'
			}
		});
	} else {
		// Player sees only their own registrations
		registrations = await prisma.registration.findMany({
			where: {
				userId: user?.id
			},
			include: {
				user: true,
				tournament: true
			},
			orderBy: {
				createdAt: 'desc'
			}
		});
	}

	return {
		user,
		tournaments,
		players,
		registrations
	};
}