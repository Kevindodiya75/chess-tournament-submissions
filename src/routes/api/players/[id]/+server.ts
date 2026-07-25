import { json } from '@sveltejs/kit';
import prisma from '$lib/server/prisma';

export async function PUT({ params, request }) {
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

		await prisma.player.update({
			where: {
				id: params.id
			},
			data: {
				fullName,
				fideId: fideId || null,
				email: email || null,
				phone: phone || null,
				rating: Number(rating),
				country: country || null,
				dateOfBirth: dateOfBirth ? new Date(dateOfBirth) : null
			}
		});

		return json({
			message: "Player updated successfully!"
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

export async function DELETE({ params }) {
	try {
		await prisma.player.delete({
			where: {
				id: params.id
			}
		});

		return json({
			message: "Player deleted successfully!"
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