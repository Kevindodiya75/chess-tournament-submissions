import prisma from "$lib/server/prisma";
import { redirect, error } from "@sveltejs/kit";
import type { PageServerLoad } from "./$types";

export const load: PageServerLoad = async ({ params, locals }) => {
	// User must be logged in
	if (!locals.user) {
		throw redirect(302, "/login");
	}

	// Only Admin and Organizer can access this page
	if (
		locals.user.role !== "ADMIN" &&
		locals.user.role !== "ORGANIZER"
	) {
		throw redirect(302, "/tournaments");
	}

	// Fetch the tournament
	const tournament = await prisma.tournament.findUnique({
		where: {
			id: params.id
		}
	});

	// Tournament not found
	if (!tournament) {
		throw error(404, "Tournament not found");
	}

	return {
		user: locals.user,
		tournament
	};
};