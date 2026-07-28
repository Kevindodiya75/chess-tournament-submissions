const tournamentModel = require("../models/tournamentModel");
const playerModel = require("../models/playerModel");
const matchModel = require("../models/matchModel");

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
  const { playerId } = req.body;

  // Check tournament exists
  const tournament = await tournamentModel.getTournamentById(tournamentId);

  if (!tournament) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  // Check player exists
  const player = await playerModel.getPlayerById(playerId);

  if (!player) {
    return res.status(404).json({
      message: "Player not found"
    });
  }

  // Check duplicate registration
  const isRegistered = await tournamentModel.isPlayerRegistered(
    tournamentId,
    playerId
  );

  if (isRegistered) {
    return res.status(409).json({
      message: "Player is already registered"
    });
  }

  // Register player
  await tournamentModel.registerPlayer(tournamentId, playerId);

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

  // Check if matches already exist
  const existingMatches = await matchModel.getMatchesByTournamentId(id);

  if (existingMatches.length > 0) {
    return res.status(400).json({
      message: "Matches have already been generated for this tournament"
    });
  }

  // Get registered players
  const players = await tournamentModel.getTournamentPlayers(id);

  if (players.length < 2) {
    return res.status(400).json({
      message: "At least 2 players are required"
    });
  }

  if (players.length % 2 !== 0) {
    return res.status(400).json({
      message: "Tournament must have an even number of players"
    });
  }

  // Shuffle players
  players.sort(() => Math.random() - 0.5);

  // Create matches
  for (let i = 0; i < players.length; i += 2) {
    await matchModel.createMatch({
      tournamentId: id,
      player1Id: players[i].id,
      player2Id: players[i + 1].id,
      round: 1
    });
  }

  return res.status(201).json({
    message: "Matches generated successfully"
  });
}


async function playTournament(req, res) {
  const { id } = req.params;

  // Check tournament exists
  const tournament = await tournamentModel.getTournamentById(id);

  if (!tournament) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  // Get all matches
  const matches = await matchModel.getMatchesByTournamentId(id);

  if (matches.length === 0) {
    return res.status(400).json({
      message: "No matches found for this tournament"
    });
  }

  // Randomly select winners
  for (const match of matches) {
    const winner =
      Math.random() < 0.5
        ? match.player1_id
        : match.player2_id;

    await matchModel.updateWinner(match.id, winner);
  }

  return res.status(200).json({
    message: "Tournament played successfully"
  });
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

