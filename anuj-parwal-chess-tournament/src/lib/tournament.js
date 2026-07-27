function copyPlayer(player) {
	return {
		id: player.id,
		name: player.name,
		email: player.email,
		rating: player.rating
	};
}

function shufflePlayers(players) {
	const shuffledPlayers = players.map(copyPlayer);

	for (let index = shuffledPlayers.length - 1; index > 0; index--) {
		const randomIndex = Math.floor(Math.random() * (index + 1));

		[shuffledPlayers[index], shuffledPlayers[randomIndex]] = [
			shuffledPlayers[randomIndex],
			shuffledPlayers[index]
		];
	}

	return shuffledPlayers;
}

function createMatch(round, matchNumber, playerOne, playerTwo, tournamentId) {
	const playerOneWins = Math.random() < 0.5;

	return {
		id: `${tournamentId}-${matchNumber}`,
		round,
		matchNumber,
		playerOne,
		playerTwo,
		winner: playerOneWins ? playerOne : playerTwo,
		loser: playerOneWins ? playerTwo : playerOne
	};
}

export function createTournamentMatches(players, tournamentId) {
	if (!Array.isArray(players) || players.length !== 4) {
		throw new Error('Exactly four players are required.');
	}

	const shuffledPlayers = shufflePlayers(players);

	const semifinalOne = createMatch(
		'Semifinal',
		1,
		shuffledPlayers[0],
		shuffledPlayers[1],
		tournamentId
	);

	const semifinalTwo = createMatch(
		'Semifinal',
		2,
		shuffledPlayers[2],
		shuffledPlayers[3],
		tournamentId
	);

	const thirdPlaceMatch = createMatch(
		'Third Place',
		3,
		semifinalOne.loser,
		semifinalTwo.loser,
		tournamentId
	);

	const finalMatch = createMatch(
		'Final',
		4,
		semifinalOne.winner,
		semifinalTwo.winner,
		tournamentId
	);

	const matches = [
		semifinalOne,
		semifinalTwo,
		thirdPlaceMatch,
		finalMatch
	];

	const rankings = [
		{
			position: 1,
			player: finalMatch.winner
		},
		{
			position: 2,
			player: finalMatch.loser
		},
		{
			position: 3,
			player: thirdPlaceMatch.winner
		}
	];

	return {
		matches,
		rankings
	};
}
