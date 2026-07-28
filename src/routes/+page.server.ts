import { prisma } from "$lib/server/prisma";

export async function load() {
	const totalPlayers = await prisma.player.count();

	const players = await prisma.player.findMany({
		orderBy: {
			rating: "desc"
		}
	});

	const totalTournaments = await prisma.tournament.count();

	const upcoming = await prisma.tournament.count({
		where: {
			status: "UPCOMING"
		}
	});

	const completed = await prisma.tournament.count({
		where: {
			status: "COMPLETED"
		}
	});


	const totalRegistrations =
		await prisma.tournamentPlayer.count();

	const totalMatches =
		await prisma.match.count();

	const averageAge =
		players.length === 0
			? 0
			: Math.round(
					players.reduce((a, b) => a + b.age, 0) /
						players.length
				);

	const averageRating =
		players.length === 0
			? 0
			: Math.round(
					players.reduce((a, b) => a + b.rating, 0) /
						players.length
				);

	return {
		playerStats: {
			totalPlayers,
			averageAge,
			averageRating,
			highestRated: players[0] ?? null,
			lowestRated:
				players.length > 0
					? players[players.length - 1]
					: null
		},

		tournamentStats: {
			totalTournaments,
			upcoming,
			completed,
			totalRegistrations,
			totalMatches
		}
	};
}