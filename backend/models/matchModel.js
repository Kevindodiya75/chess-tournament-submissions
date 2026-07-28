const { getDatabase } = require("../database/database");

async function createMatch(matchData) {
  const db = getDatabase();

  const result = await db.run(
    `
    INSERT INTO Matches (
      tournament_id,
      player1_id,
      player2_id,
      round
    )
    VALUES (?, ?, ?, ?)
    `,
    [
      matchData.tournamentId,
      matchData.player1Id,
      matchData.player2Id,
      matchData.round
    ]
  );

  return result.lastID;
}

async function getAllMatches() {
  const db = getDatabase();

  const matches = await db.all(`
    SELECT *
    FROM Matches
  `);

  return matches;
}

async function getMatchById(id) {
  const db = getDatabase();

  const match = await db.get(
    `
    SELECT *
    FROM Matches
    WHERE id = ?
    `,
    [id]
  );

  return match;
}

async function updateMatch(id, winnerId) {
  const db = getDatabase();

  await db.run(
    `
    UPDATE Matches
    SET winner_id = ?
    WHERE id = ?
    `,
    [winnerId, id]
  );
}

async function deleteMatch(id) {
  const db = getDatabase();

  await db.run(
    `
    DELETE FROM Matches
    WHERE id = ?
    `,
    [id]
  );
}

module.exports = {
  createMatch,
  getAllMatches,
  getMatchById,
  updateMatch,
  deleteMatch
};