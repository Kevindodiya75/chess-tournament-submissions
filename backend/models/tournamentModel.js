const { getDatabase } = require("../database/database");

async function createTournament(tournamentData) {
  const db = getDatabase();
  const result = await db.run(
    `
        INSERT INTO Tournaments (name, location, date)
        VALUES (?, ?, ?)
        `,
    [
      tournamentData.name,
      tournamentData.location,
      tournamentData.date
    ]
  );

  return result.lastID;

}

async function getAllTournaments() {
  const db = getDatabase();

  const tournaments = await db.all(`
    SELECT * FROM Tournaments
  `);

  return tournaments;

}

async function getTournamentById(id) {
  const db = getDatabase();

  const tournament = await db.get(`
    SELECT * FROM Tournaments WHERE id = ?
  `, [id]);

  return tournament;

}

async function updateTournament(id, tournamentData) {
  const db = getDatabase();

  const result = await db.run(
    `
      UPDATE Tournaments
      SET
        name = ?,
        location = ?,
        date = ?
      WHERE id = ?
    `,
    [
      tournamentData.name,
      tournamentData.location,
      tournamentData.date,
      id
    ]
  );

  return result.changes;

}

async function deleteTournament(id) {
  const db = getDatabase();

  const result = await db.run(`
    DELETE FROM Tournaments WHERE id = ?
  `, [id]);

  return result.changes;

}

async function registerPlayer(tournamentId, playerId) {
  const db = getDatabase();

  const result = await db.run(
    `
      INSERT INTO TournamentPlayers (tournament_id, player_id)
      VALUES (?, ?)
    `,
    [tournamentId, playerId]
  );

  return result.lastID;

}
async function isPlayerRegistered(tournamentId, playerId) {
  const db = getDatabase();

  const result = await db.get(
    `
      SELECT * FROM TournamentPlayers
      WHERE tournament_id = ? AND player_id = ?
    `,
    [tournamentId, playerId]
  );

  return !!result;

}
async function getTournamentPlayers(tournamentId) {
  const db = getDatabase();

  const players = await db.all(
    `
    SELECT
      Players.id,
      Players.name,
      Players.rating,
      Players.age,
      Players.country
    FROM TournamentPlayers
    JOIN Players
      ON TournamentPlayers.player_id = Players.id
    WHERE TournamentPlayers.tournament_id = ?
    `,
    [tournamentId]
  );

  return players;
}

async function unregisterPlayer(tournamentId, playerId) {
  const db = getDatabase();

  const result = await db.run(
    `
    DELETE FROM TournamentPlayers
    WHERE tournament_id = ? AND player_id = ?
    `,
    [tournamentId, playerId]
  );

  return result.changes;
}

module.exports = {
  createTournament,
  getAllTournaments,
  getTournamentById,
  updateTournament,
  deleteTournament,
  registerPlayer,
  isPlayerRegistered,
  getTournamentPlayers,
  unregisterPlayer
};