import prisma from "$lib/server/prisma";

export async function load() {
	const players = await prisma.user.findMany({
		where: {
			role: "PLAYER"
		}
	});

	const matches = await prisma.match.findMany({
		where: {
			status: "Completed",
			NOT: {
				winnerName: null
			}
		}
	});

	const rankings = players
		.map((player) => {
			const wins = matches.filter(
				(match) => match.winnerName === player.name
			).length;

			return {
				id: player.id,
				name: player.name,
				wins,
				points: wins * 2
			};
		})
		.sort((a, b) => b.points - a.points);

	return {
		rankings: rankings.slice(0, 3)
	};
}