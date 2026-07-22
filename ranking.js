const db = require("./database");

function showRanking() {

    const sql = `
        SELECT
            players.id,
            players.name,
            COUNT(matches.winner) AS wins
        FROM players
        LEFT JOIN matches
            ON players.id = matches.winner
        GROUP BY players.id
        ORDER BY wins DESC
        LIMIT 3
    `;

    db.all(sql, [], (err, rows) => {

        if (err) {
            console.log(err.message);
            return;
        }

        console.log("\n===== FINAL RANKING =====\n");

        if(rows.length > 0)
            console.log("🥇 1st Place :", rows[0].name, "-", rows[0].wins, "Wins");

        if(rows.length > 1)
            console.log("🥈 2nd Place :", rows[1].name, "-", rows[1].wins, "Wins");

        if(rows.length > 2)
            console.log("🥉 3rd Place :", rows[2].name, "-", rows[2].wins, "Wins");

        console.log("\nComplete Ranking");
        console.table(rows);

    });

}

module.exports = {
    showRanking
};