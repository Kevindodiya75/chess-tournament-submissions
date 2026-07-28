import { prisma } from "./prisma";

export async function getTournament(id: number) {
  return prisma.tournament.findUnique({
    where: { id },
    include: {
      players: {
        include: {
          player: true
        }
      }
    }
  });
}

export async function getAvailablePlayers() {
  return prisma.player.findMany({
    orderBy: {
      name: "asc"
    }
  });
}

export async function addPlayerToTournament(
  tournamentId: number,
  playerId: number
) {
  const tournament = await prisma.tournament.findUnique({
    where: {
      id: tournamentId
    },
    include: {
      matches: true
    }
  });

  if (!tournament) {
    throw new Error("Tournament not found");
  }

  if (
    tournament.status === "COMPLETED" ||
    tournament.matches.length > 0
  ) {
    throw new Error(
      "Cannot add players after matches have been generated."
    );
  }

  return prisma.tournamentPlayer.create({
    data: {
      tournamentId,
      playerId
    }
  });
}

export async function generateRoundOne(tournamentId: number) {
  const tournament = await prisma.tournament.findUnique({
    where: { id: tournamentId },
    include: {
      players: true
    }
  });

  if (!tournament) throw new Error("Tournament not found");

  const ids = tournament.players.map((p) => p.playerId);

  // Shuffle
  for (let i = ids.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [ids[i], ids[j]] = [ids[j], ids[i]];
  }

  const matches = [];

  for (let i = 0; i < ids.length - 1; i += 2) {
    matches.push({
      tournamentId,
      player1Id: ids[i],
      player2Id: ids[i + 1],
      round: 1
    });
  }

  await prisma.match.createMany({
    data: matches
  });
}

export async function getMatches(tournamentId: number) {
  return prisma.match.findMany({
    where: {
      tournamentId
    },
    include: {
      player1: true,
      player2: true,
      winner: true
    },
    orderBy: {
      round: "asc"
    }
  });
}

export async function playTournament(tournamentId: number) {

  const tournament = await prisma.tournament.findUnique({
    where: { id: tournamentId }
  });

  if (!tournament) {
    throw new Error("Tournament not found");
  }

  if (tournament.status === "COMPLETED") {
    return;
  }

  let currentRound = 1;

  while (true) {
    const matches = await prisma.match.findMany({
      where: {
        tournamentId,
        round: currentRound
      },
      orderBy: {
        id: "asc"
      }
    });

    if (matches.length === 0) break;

    const winners: number[] = [];

    for (const match of matches) {
      const winner =
        Math.random() < 0.5
          ? match.player1Id
          : match.player2Id;

      winners.push(winner);

      await prisma.match.update({
        where: { id: match.id },
        data: {
          winnerId: winner,
          playedAt: new Date()
        }
      });
    }

    if (winners.length === 1) {
      await prisma.tournament.update({
        where: {
          id: tournamentId
        },
        data: {
          status: "COMPLETED"
        }
      });

      break;
    }

    const nextRound = [];

    for (let i = 0; i < winners.length - 1; i += 2) {
      nextRound.push({
        tournamentId,
        player1Id: winners[i],
        player2Id: winners[i + 1],
        round: currentRound + 1
      });
    }

    await prisma.match.createMany({
      data: nextRound
    });

    currentRound++;
  }
}

export async function getRankings(tournamentId: number) {
  const matches = await prisma.match.findMany({
    where: {
      tournamentId
    },
    include: {
      player1: true,
      player2: true,
      winner: true
    },
    orderBy: {
      round: "desc"
    }
  });

  if (matches.length === 0) return null;

  const final = matches.find(m => m.round === Math.max(...matches.map(x => x.round)));

  if (!final || !final.winner) return null;

  const champion = final.winner;

  const runnerUp =
    final.player1Id === champion.id
      ? final.player2
      : final.player1;

  const semiFinals = matches.filter(
    m => m.round === final.round - 1 && m.winner
  );

  const third =
    semiFinals.length > 0
      ? semiFinals[0].player1Id === semiFinals[0].winnerId
        ? semiFinals[0].player2
        : semiFinals[0].player1
      : null;

  return {
    champion,
    runnerUp,
    third
  };
}