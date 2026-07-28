const matchModel = require("../models/matchModel");
const tournamentModel = require("../models/tournamentModel");
const playerModel = require("../models/playerModel");

async function createMatch(req, res) {
  const {
    tournamentId,
    player1Id,
    player2Id,
    round
  } = req.body;

  // Check if tournament exists
  const tournament = await tournamentModel.getTournamentById(tournamentId);

  if (!tournament) {
    return res.status(404).json({
      message: "Tournament not found"
    });
  }

  // Check if player 1 exists
  const player1 = await playerModel.getPlayerById(player1Id);

  if (!player1) {
    return res.status(404).json({
      message: "Player 1 not found"
    });
  }

  // Check if player 2 exists
  const player2 = await playerModel.getPlayerById(player2Id);

  if (!player2) {
    return res.status(404).json({
      message: "Player 2 not found"
    });
  }

  // Players cannot play against themselves
  if (player1Id === player2Id) {
    return res.status(400).json({
      message: "A player cannot play against themselves"
    });
  }

  // Check if player 1 is registered
  const player1Registered =
    await tournamentModel.isPlayerRegistered(
      tournamentId,
      player1Id
    );

  if (!player1Registered) {
    return res.status(400).json({
      message: "Player 1 is not registered in this tournament"
    });
  }

  // Check if player 2 is registered
  const player2Registered =
    await tournamentModel.isPlayerRegistered(
      tournamentId,
      player2Id
    );

  if (!player2Registered) {
    return res.status(400).json({
      message: "Player 2 is not registered in this tournament"
    });
  }

  const matchId = await matchModel.createMatch({
    tournamentId,
    player1Id,
    player2Id,
    round
  });

  return res.status(201).json({
    message: "Match created successfully",
    id: matchId
  });
}

async function getAllMatches(req, res) {
  const matches = await matchModel.getAllMatches();

  return res.status(200).json(matches);
}
async function getMatchById(req, res) {
  const { id } = req.params;

  const match = await matchModel.getMatchById(id);

  if (!match) {
    return res.status(404).json({
      message: "Match not found"
    });
  }

  return res.status(200).json(match);
}

async function updateMatch(req, res) {
  const { id } = req.params;
  const { winnerId } = req.body;

  // Check if match exists
  const match = await matchModel.getMatchById(id);

  if (!match) {
    return res.status(404).json({
      message: "Match not found"
    });
  }

  // Check if winner exists
  const winner = await playerModel.getPlayerById(winnerId);

  if (!winner) {
    return res.status(404).json({
      message: "Winner not found"
    });
  }

  // Winner must be one of the players
  if (
    winnerId !== match.player1_id &&
    winnerId !== match.player2_id
  ) {
    return res.status(400).json({
      message: "Winner must be one of the players in the match"
    });
  }

  await matchModel.updateMatch(id, winnerId);

  return res.status(200).json({
    message: "Match updated successfully"
  });
}
async function deleteMatch(req, res) {
  const { id } = req.params;

  // Check if match exists
  const match = await matchModel.getMatchById(id);

  if (!match) {
    return res.status(404).json({
      message: "Match not found"
    });
  }

  await matchModel.deleteMatch(id);

  return res.status(200).json({
    message: "Match deleted successfully"
  });
}

module.exports = {
  createMatch,
  getAllMatches,
  getMatchById,
  updateMatch,
  deleteMatch
};
