import prisma from "$lib/server/prisma";
import { error } from "@sveltejs/kit";

export async function load({ params }) {
	const tournament = await prisma.tournament.findUnique({
		where: {
			id: params.id
		},
		include: {
			registrations: {
				include: {
					user: true
				}
			},
			matches: true
		}
	});

	if (!tournament) {
		throw error(404, "Tournament not found");
	}

	return {
		tournament
	};
}