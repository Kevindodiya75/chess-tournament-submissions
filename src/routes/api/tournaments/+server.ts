import { json } from '@sveltejs/kit';
import prisma from '$lib/server/prisma';

export async function POST({ request, locals }) {
	try {
		// Check if user is logged in
		if (!locals.user) {
			return json(
				{ message: 'Please login first.' },
				{ status: 401 }
			);
		}

		// ✅ Only organizers can create tournaments
		if (locals.user.role !== 'ORGANIZER') {
			return json(
				{ message: 'Only organizers can create tournaments.' },
				{ status: 403 }
			);
		}

		const {
			name,
			location,
			startDate,
			endDate,
			description
		} = await request.json();

		// Validate input
		if (!name || !location || !startDate || !endDate) {
			return json(
				{ message: 'Please fill all required fields.' },
				{ status: 400 }
			);
		}

		// Create tournament
		const tournament = await prisma.tournament.create({
			data: {
				name,
				location,
				startDate: new Date(startDate),
				endDate: new Date(endDate),
				description,
				organizerId: locals.user.id
			}
		});

		return json(
			{
				message: 'Tournament created successfully!',
				tournament
			},
			{ status: 201 }
		);
	} catch (error) {
		console.error(error);

		return json(
			{ message: 'Internal server error.' },
			{ status: 500 }
		);
	}
}