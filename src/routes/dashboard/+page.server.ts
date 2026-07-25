import prisma from '$lib/server/prisma';

export async function load() {
	const totalPlayers = await prisma.user.count({
		where: {
			role: "PLAYER"
		}
	});

	const totalTournaments = await prisma.tournament.count();

	const totalRegistrations = await prisma.registration.count();

	const totalMatches = await prisma.match.count();

	const completedMatches = await prisma.match.count({
		where: {
			status: "Completed"
		}
	});

	return {
		totalPlayers,
		totalTournaments,
		totalRegistrations,
		totalMatches,
		completedMatches
	};
}