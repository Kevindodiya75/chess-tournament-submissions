import { json } from '@sveltejs/kit';
import prisma from '$lib/server/prisma';

export async function POST({ request }) {
	try {
		const { tournamentId } = await request.json();

		// Get all registered players
		const registrations = await prisma.registration.findMany({
			where: {
				tournamentId
			},
			include: {
				user: true
			},
			orderBy: {
				createdAt: 'asc'
			}
		});

		if (registrations.length < 2) {
			return json(
				{
					message: 'At least 2 players are required.'
				},
				{ status: 400 }
			);
		}

		// Prevent generating fixtures twice
		const existingMatches = await prisma.match.count({
			where: {
				tournamentId
			}
		});

		if (existingMatches > 0) {
			return json(
				{
					message: 'Fixtures already generated.'
				},
				{ status: 400 }
			);
		}

		const matches = [];

		// Pair players sequentially
		for (let i = 0; i < registrations.length - 1; i += 2) {
			matches.push({
				tournamentId,
				player1Name: registrations[i].user.name,
				player2Name: registrations[i + 1].user.name,
				round: 1
			});
		}

		await prisma.match.createMany({
			data: matches
		});

		return json({
			message: 'Fixtures generated successfully!'
		});
	} catch (error) {
		console.error(error);

		return json(
			{
				message: 'Internal server error.'
			},
			{ status: 500 }
		);
	}
}