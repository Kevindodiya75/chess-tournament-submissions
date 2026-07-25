import { json } from '@sveltejs/kit';
import prisma from '$lib/server/prisma';

export async function DELETE({ params }) {
	try {
		await prisma.registration.delete({
			where: {
				id: params.id
			}
		});

		return json({
			message: "Registration deleted successfully!"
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