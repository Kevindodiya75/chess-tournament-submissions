import { json } from '@sveltejs/kit';
import prisma from '$lib/server/prisma';

export async function POST({ request }) {
	try {
		const {
			fullName,
			fideId,
			email,
			phone,
			rating,
			country,
			dateOfBirth
		} = await request.json();

		const player = await prisma.player.create({
			data: {
				fullName,
				fideId: fideId || null,
				email: email || null,
				phone,
				rating: Number(rating),
				country,
				dateOfBirth: dateOfBirth ? new Date(dateOfBirth) : null
			}
		});

		return json({
			message: 'Player created successfully!',
			player
		});
	} catch (error) {
		console.error(error);

		return json(
			{
				message: 'Internal server error'
			},
			{ status: 500 }
		);
	}
}