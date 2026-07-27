const playerModel = require("../models/playerModel");

async function createPlayer(req, res) {

  const playerData = req.body;

  const playerId = await playerModel.createPlayer(playerData);

  res.status(201).json({
    message: "Player created successfully",
    id: playerId
  });
}
async function getAllPlayers(req, res) {

  const players = await playerModel.getAllPlayers();

  res.json(players);

}
async function getPlayerById(req, res) {
  const playerId = req.params.id;

  const player = await playerModel.getPlayerById(playerId);

  if (player) {
    res.json(player);
  } else {
    res.status(404).json({ message: "Player not found" });
  }

}

async function updatePlayer(req, res) {

  const playerId = req.params.id;
  const playerData = req.body;

  const changes = await playerModel.updatePlayer(playerId, playerData);

  if (changes === 0) {
    return res.status(404).json({
      message: "Player not found"
    });
  }

  res.json({
    message: "Player updated successfully"
  });

}

async function deletePlayer(req, res) {
  const playerId = req.params.id;

  const changes = await playerModel.deletePlayer(playerId);

  if (changes === 0) {
    return res.status(404).json({
      message: "Player not found"
    });
  }

  res.json({
    message: "Player deleted successfully"
  });

}

module.exports = {
  createPlayer,
  getAllPlayers,
  getPlayerById,
  updatePlayer,
  getAllPlayers,
  deletePlayer

};