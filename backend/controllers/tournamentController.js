const tournamentModel = require("../models/tournamentModel");
const playerModel = require("../models/playerModel");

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

module.exports = {
  createTournament,
  getAllTournaments,
  getTournamentById,
  updateTournament,
  deleteTournament,
  registerPlayer,
  getTournamentPlayers,
  unregisterPlayer


};

