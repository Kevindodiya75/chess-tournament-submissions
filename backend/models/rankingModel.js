const { getDatabase } = require("../database/database");

async function getRankings(tournamentId) {
  const db = getDatabase();

  return await db.get(
    `
        SELECT
            p1.name AS first_place,
            p2.name AS second_place,
            p3.name AS third_place
        FROM Tournaments t
        LEFT JOIN Players p1
            ON t.first_place = p1.id
        LEFT JOIN Players p2
            ON t.second_place = p2.id
        LEFT JOIN Players p3
            ON t.third_place = p3.id
        WHERE t.id = ?
        `,
    [tournamentId]
  );
}

module.exports = {
  getRankings
};