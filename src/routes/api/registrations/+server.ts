import { json } from "@sveltejs/kit";
import prisma from "$lib/server/prisma";

export async function POST({ request, locals }) {
	try {
		const { tournamentId, playerId } = await request.json();

		const user = locals.user;

		if (!user) {
			return json(
				{ message: "Please login first." },
				{ status: 401 }
			);
		}

		// Decide which player is being registered
		let userId = user.id;

		if (
			(user.role === "ADMIN" || user.role === "ORGANIZER") &&
			playerId
		) {
			userId = playerId;
		}

		// Check duplicate registration
		const existing = await prisma.registration.findUnique({
			where: {
				userId_tournamentId: {
					userId,
					tournamentId
				}
			}
		});

		if (existing) {
			return json(
				{
					message: "Player is already registered for this tournament."
				},
				{ status: 400 }
			);
		}

		// Create registration
		const registration = await prisma.registration.create({
			data: {
				userId,
				tournamentId
			},
			include: {
				user: true,
				tournament: true
			}
		});

		return json({
			message: "Tournament registration successful!",
			registration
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