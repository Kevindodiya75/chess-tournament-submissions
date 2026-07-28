const tournamentModel = require("../models/tournamentModel");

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

module.exports = {
  createTournament,
  getAllTournaments,
  getTournamentById,
  updateTournament,
  deleteTournament
};