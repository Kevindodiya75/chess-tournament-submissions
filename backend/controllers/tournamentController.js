const tournamentModel = require("../models/tournamentModel");
const playerModel = require("../models/playerModel");
const matchModel = require("../models/matchModel");
const {
  buildNextRoundMatches,
  buildNextRoundEntrants,
  selectRoundChampion
} = require("../utils/tournamentEngine");

async function createTournament(req, res) {

  const tournamentData = req.body;

  const tournamentId = await tournamentModel.createTournament(tournamentData);

  res.status(201).json({
    message: "Tournament created successfully",
    id: tournamentId
  });

}

async function getAllTournaments(req, res) {

  const tournaments = await tournamentModel.getAllTournaments();

  res.json(tournaments);

}

async function getTournamentById(req, res) {
  const tournamentId = req.params.id;

  const tournament = await tournamentModel.getTournamentById(tournamentId);

  if (tournament) {
    res.json(tournament);
  } else {
    res.status(404).json({ message: "Tournament not found" });
  }

}

async function updateTournament(req, res) {

  const tournamentId = req.params.id;
  const tournamentData = req.body;

  const changes = await tournamentModel.updateTournament(tournamentId, tournamentData);

  if (changes === 0) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  res.json({
    message: "Tournament updated successfully"
  });

}

async function deleteTournament(req, res) {
  const tournamentId = req.params.id;

  const changes = await tournamentModel.deleteTournament(tournamentId);

  if (changes === 0) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  res.json({
    message: "Tournament deleted successfully"
  });

}

async function registerPlayer(req, res) {

  const tournamentId = req.params.id;
  const { player_id } = req.body;

  // Check tournament exists
  const tournament = await tournamentModel.getTournamentById(tournamentId);

  if (!tournament) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  // Check player exists
  const player = await playerModel.getPlayerById(player_id);

  if (!player) {
    return res.status(404).json({
      message: "Player not found"
    });
  }

  // Check duplicate registration
  const isRegistered = await tournamentModel.isPlayerRegistered(
    tournamentId,
    player_id
  );

  if (isRegistered) {
    return res.status(409).json({
      message: "Player is already registered"
    });
  }

  // Register player
  await tournamentModel.registerPlayer(tournamentId, player_id);

  return res.status(201).json({
    message: "Player registered successfully"
  });

}
async function getTournamentPlayers(req, res) {
  const tournamentId = req.params.id;

  const tournament = await tournamentModel.getTournamentById(tournamentId);

  if (!tournament) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  const players = await tournamentModel.getTournamentPlayers(tournamentId);

  return res.status(200).json(players);
}

async function unregisterPlayer(req, res) {
  const tournamentId = req.params.id;
  const playerId = req.params.playerId;

  const tournament = await tournamentModel.getTournamentById(tournamentId);

  if (!tournament) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  const player = await playerModel.getPlayerById(playerId);

  if (!player) {
    return res.status(404).json({
      message: "Player not found"
    });
  }

  const isRegistered = await tournamentModel.isPlayerRegistered(
    tournamentId,
    playerId
  );

  if (!isRegistered) {
    return res.status(404).json({
      message: "Player is not registered in this tournament"
    });
  }

  await tournamentModel.unregisterPlayer(tournamentId, playerId);

  return res.status(200).json({
    message: "Player unregistered successfully"
  });
}

async function generateMatches(req, res) {
  const { id } = req.params;

  // Check tournament exists
  const tournament = await tournamentModel.getTournamentById(id);

  if (!tournament) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  // // Check if matches already exist
  // const existingMatches = await matchModel.getMatchesByTournamentId(id);

  // if (existingMatches.length > 0) {
  //   return res.status(400).json({
  //     message: "Matches have already been generated for this tournament"
  //   });
  // }

  // Get registered players
  const players = await tournamentModel.getTournamentPlayers(id);
  // const players = await playerModel.getAllPlayers()

  if (players.length < 2) {
    return res.status(400).json({
      message: "Not enough players to generate matches"
    });
  }

  const existingMatches = await matchModel.getMatchesByTournamentId(id);

  for (const match of existingMatches) {
    await matchModel.deleteMatch(match.id);
  }

  // Shuffle players
  players.sort(() => Math.random() - 0.5);

  const initialPlayerIds = players.map((player) => player.id);
  const roundOneMatches = buildNextRoundMatches(initialPlayerIds, 1);

  for (const match of roundOneMatches) {
    await matchModel.createMatch({
      tournamentId: id,
      player1Id: match.playerIds[0],
      player2Id: match.playerIds[1],
      round: match.round
    });
  }

  return res.status(201).json({
    message: "Matches generated successfully"
  });
}

async function playTournament(req, res) {
  const { id } = req.params;

  const tournament = await tournamentModel.getTournamentById(id);

  if (!tournament) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  const registeredPlayers = await tournamentModel.getTournamentPlayers(id);

  if (registeredPlayers.length < 2) {
    return res.status(400).json({
      message: "Not enough players to play tournament"
    });
  }

  let roundEntrants = registeredPlayers.map((player) => player.id);
  let roundNumber = 1;

  // We will store the players eliminated right before the final to determine 3rd place
  let thirdPlaceCandidates = [];

  while (roundEntrants.length > 1) {
    const existingRoundMatches = (await matchModel.getMatchesByTournamentId(id)).filter(
      (match) => match.round === roundNumber
    );

    if (existingRoundMatches.length === 0) {
      const nextRoundMatches = buildNextRoundMatches(roundEntrants, roundNumber);

      for (const match of nextRoundMatches) {
        await matchModel.createMatch({
          tournamentId: id,
          player1Id: match.playerIds[0],
          player2Id: match.playerIds[1],
          round: match.round
        });
      }
    }

    const roundMatches = (await matchModel.getMatchesByTournamentId(id)).filter(
      (match) => match.round === roundNumber
    );

    const pendingMatches = roundMatches.filter(
      (match) => match.winner_id == null && match.winnerId == null
    );

    // Play all pending matches for this round
    for (const match of pendingMatches) {
      const player1 = match.player1_id ?? match.player1Id;
      const player2 = match.player2_id ?? match.player2Id;
      const winner = Math.random() < 0.5 ? player1 : player2;

      await matchModel.updateWinner(match.id, winner);
    }

    const completedMatches = (await matchModel.getMatchesByTournamentId(id)).filter(
      (match) => match.round === roundNumber
    );

    const roundWinners = completedMatches
      .map((match) => match.winner_id ?? match.winnerId)
      .filter((winnerId) => winnerId != null);

    // Determine who advances and who gets knocked out
    const nextRoundEntrants = buildNextRoundEntrants(roundEntrants, completedMatches, roundWinners);
    const eliminatedThisRound = roundEntrants.filter((playerId) => !nextRoundEntrants.includes(playerId));

    // If exactly 2 players advance, the NEXT round is the Final. 
    // The players eliminated THIS round are our 3rd place contenders.
    if (nextRoundEntrants.length === 2) {
      thirdPlaceCandidates = eliminatedThisRound;
    }

    // If exactly 1 player advances, the tournament just finished the Final match.
    if (nextRoundEntrants.length === 1) {
      const firstPlace = nextRoundEntrants[0];
      const secondPlace = eliminatedThisRound[0]; // The single loser of the 1v1 final
      let thirdPlace = null;

      // Resolve 3rd place
      if (thirdPlaceCandidates.length === 1) {
        // Only 1 player was knocked out in the semi-final (due to a bye)
        thirdPlace = thirdPlaceCandidates[0];
      } else if (thirdPlaceCandidates.length === 2) {
        // 2 players knocked out in the semi-final. Play a 3rd-Place Playoff!
        const p1 = thirdPlaceCandidates[0];
        const p2 = thirdPlaceCandidates[1];
        const playoffRound = roundNumber + 1;

        await matchModel.createMatch({
          tournamentId: id,
          player1Id: p1,
          player2Id: p2,
          round: playoffRound
        });

        // Fetch to get the new match ID
        const playoffMatches = (await matchModel.getMatchesByTournamentId(id)).filter(
          (match) => match.round === playoffRound
        );
        const playoffMatch = playoffMatches[playoffMatches.length - 1];

        // Simulate playoff winner
        thirdPlace = Math.random() < 0.5 ? p1 : p2;
        await matchModel.updateWinner(playoffMatch.id, thirdPlace);
      }

      // NOTE: You will need to update your tournamentModel to accept 
      // an object with all three winners, rather than just one championId.
      await tournamentModel.setTournamentWinners(id, {
        firstPlace,
        secondPlace,
        thirdPlace
      });

      return res.status(200).json({
        message: "Tournament completed successfully",
        firstPlace,
        secondPlace,
        thirdPlace
      });
    }

    // Setup for the next standard round
    roundEntrants = nextRoundEntrants;
    roundNumber += 1;
  }
}

async function getRankings(req, res) {
  const { id } = req.params;

  // Check tournament exists
  const tournament = await tournamentModel.getTournamentById(id);

  if (!tournament) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  const rankings = await matchModel.getTournamentRankings(id);

  return res.status(200).json({
    first: rankings[0] || null,
    second: rankings[1] || null,
    third: rankings[2] || null
  });
}
module.exports = {
  createTournament,
  getAllTournaments,
  getTournamentById,
  updateTournament,
  deleteTournament,
  registerPlayer,
  getTournamentPlayers,
  unregisterPlayer,
  generateMatches,
  playTournament,
  getRankings


};

