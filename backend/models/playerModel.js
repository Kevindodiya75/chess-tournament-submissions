const { getDatabase } = require("../database/database");

async function createPlayer(playerData) {
  const db = getDatabase();

  const result = await db.run(
    `
        INSERT INTO Players (name, rating, age, country)
        VALUES (?, ?, ?, ?)
        `,
    [
      playerData.name,
      playerData.rating,
      playerData.age,
      playerData.country
    ]
  );

  return result.lastID;
}

async function getAllPlayers() {
  const db = getDatabase();

  const players = await db.all(`
    SELECT * FROM Players
  `);

  return players;
}

async function getPlayerById(id) {
  const db = getDatabase();

  const player = await db.get(`
    SELECT * FROM Players WHERE id = ?
  `, [id]);

  return player;
}

async function updatePlayer(id, playerData) {
  const db = getDatabase();

  const result = await db.run(
    `
      UPDATE Players
      SET
        name = ?,
        rating = ?,
        age = ?,
        country = ?
      WHERE id = ?
    `,
    [
      playerData.name,
      playerData.rating,
      playerData.age,
      playerData.country,
      id
    ]
  );

  return result.changes;
}

async function deletePlayer(id) {
  const db = getDatabase();

  const result = await db.run(`
    DELETE FROM Players WHERE id = ?
  `, [id]);

  return result.changes;


}

module.exports = {
  createPlayer,
  getAllPlayers,
  getPlayerById,
  updatePlayer,
  deletePlayer
};