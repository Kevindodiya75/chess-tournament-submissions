import { json } from '@sveltejs/kit';
import prisma from '$lib/server/prisma';

export async function PUT({ params, request }) {
	try {
		const { winnerName } = await request.json();

		await prisma.match.update({
			where: {
				id: params.id
			},
			data: {
				winnerName,
				status: "Completed"
			}
		});

		return json({
			message: "Match updated successfully!"
		});
	} catch (error) {
		console.error(error);

		return json(
			{
				message: "Internal server error."
			},
			{ status: 500 }
		);
	}
}