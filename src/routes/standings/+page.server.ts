import prisma from '$lib/server/prisma';

export async function load() {
	const matches = await prisma.match.findMany({
		where: {
			status: "Completed"
		},
		orderBy: {
			round: "asc"
		}
	});

	const standings: Record<
		string,
		{ player: string; wins: number; losses: number; points: number }
	> = {};

	for (const match of matches) {
		if (!standings[match.player1Name]) {
			standings[match.player1Name] = {
				player: match.player1Name,
				wins: 0,
				losses: 0,
				points: 0
			};
		}

		if (!standings[match.player2Name]) {
			standings[match.player2Name] = {
				player: match.player2Name,
				wins: 0,
				losses: 0,
				points: 0
			};
		}

		if (match.winnerName === match.player1Name) {
			standings[match.player1Name].wins++;
			standings[match.player1Name].points += 1;
			standings[match.player2Name].losses++;
		} else if (match.winnerName === match.player2Name) {
			standings[match.player2Name].wins++;
			standings[match.player2Name].points += 1;
			standings[match.player1Name].losses++;
		}
	}

	const leaderboard = Object.values(standings).sort(
		(a, b) => b.points - a.points
	);

	return {
		leaderboard
	};
}