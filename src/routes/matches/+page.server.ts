import prisma from '$lib/server/prisma';

export async function load({ locals }) {
	const user = locals.user;

	let tournaments = [];
	let matches = [];

	// ---------------- ADMIN ----------------
	if (user?.role === "ADMIN") {
		tournaments = await prisma.tournament.findMany({
			orderBy: {
				startDate: "desc"
			}
		});

		matches = await prisma.match.findMany({
			include: {
				tournament: true
			},
			orderBy: [
				{ round: "asc" },
				{ createdAt: "asc" }
			]
		});
	}

	// ---------------- ORGANIZER ----------------
	else if (user?.role === "ORGANIZER") {
		tournaments = await prisma.tournament.findMany({
			where: {
				organizerId: user.id
			},
			orderBy: {
				startDate: "desc"
			}
		});

		matches = await prisma.match.findMany({
			where: {
				tournament: {
					organizerId: user.id
				}
			},
			include: {
				tournament: true
			},
			orderBy: [
				{ round: "asc" },
				{ createdAt: "asc" }
			]
		});
	}

	// ---------------- PLAYER ----------------
	else {
		tournaments = await prisma.tournament.findMany({
			where: {
				registrations: {
					some: {
						userId: user?.id
					}
				}
			},
			orderBy: {
				startDate: "desc"
			}
		});

		matches = await prisma.match.findMany({
			where: {
				tournament: {
					registrations: {
						some: {
							userId: user?.id
						}
					}
				}
			},
			include: {
				tournament: true
			},
			orderBy: [
				{ round: "asc" },
				{ createdAt: "asc" }
			]
		});
	}

	return {
		user,
		tournaments,
		matches
	};
}