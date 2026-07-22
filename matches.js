const db = require("./database");

function shuffle(array) {
    return array.sort(() => Math.random() - 0.5);
}

function generateMatches(tournamentId) {

    const sql = `
        SELECT players.id, players.name
        FROM tournament_players
        JOIN players
        ON tournament_players.player_id = players.id
        WHERE tournament_players.tournament_id = ?
    `;

    db.all(sql, [tournamentId], (err, players) => {

        if (err) {
            console.log(err.message);
            return;
        }

        if (players.length < 2) {
            console.log("Minimum 2 players required.");
            return;
        }

        shuffle(players);

        console.log("\n===== MATCHES =====");

        for (let i = 0; i < players.length - 1; i += 2) {

            let p1 = players[i];
            let p2 = players[i + 1];

            let winner = Math.random() < 0.5 ? p1 : p2;

            console.log(`${p1.name}  VS  ${p2.name}`);
            console.log(`Winner : ${winner.name}\n`);

            db.run(
                "INSERT INTO matches(tournament_id,player1,player2,winner) VALUES(?,?,?,?)",
                [tournamentId, p1.id, p2.id, winner.id]
            );
        }

    });

}

function viewMatches() {

    db.all("SELECT * FROM matches", [], (err, rows) => {

        if (err) {
            console.log(err.message);
            return;
        }

        console.table(rows);

    });

}

module.exports = {
    generateMatches,
    viewMatches
};