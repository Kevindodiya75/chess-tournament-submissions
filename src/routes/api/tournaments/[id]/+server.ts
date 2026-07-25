import { json } from "@sveltejs/kit";
import prisma from "$lib/server/prisma";

export async function DELETE({ params, locals }) {
	try {
		// Check login
		if (!locals.user) {
			return json({ message: "Unauthorized" }, { status: 401 });
		}

		const tournament = await prisma.tournament.findUnique({
			where: {
				id: params.id
			}
		});

		if (!tournament) {
			return json(
				{ message: "Tournament not found." },
				{ status: 404 }
			);
		}

		// Admin can delete any tournament
		// Organizer can delete only their own tournament
		if (
			locals.user.role !== "ADMIN" &&
			tournament.organizerId !== locals.user.id
		) {
			return json(
				{ message: "Access denied." },
				{ status: 403 }
			);
		}

		await prisma.tournament.delete({
			where: {
				id: params.id
			}
		});

		return json({
			message: "Tournament deleted successfully!"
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

export async function PUT({ params, request, locals }) {
	try {
		// Check login
		if (!locals.user) {
			return json(
				{ message: "Unauthorized" },
				{ status: 401 }
			);
		}

		const tournament = await prisma.tournament.findUnique({
			where: {
				id: params.id
			}
		});

		if (!tournament) {
			return json(
				{ message: "Tournament not found." },
				{ status: 404 }
			);
		}

		// Admin can edit any tournament
		// Organizer can edit only their own tournament
		if (
			locals.user.role !== "ADMIN" &&
			tournament.organizerId !== locals.user.id
		) {
			return json(
				{ message: "Access denied." },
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

		await prisma.tournament.update({
			where: {
				id: params.id
			},
			data: {
				name,
				location,
				startDate: new Date(startDate),
				endDate: new Date(endDate),
				description
			}
		});

		return json({
			message: "Tournament updated successfully!"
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