const db = require("./database");

// Add Tournament
function addTournament(name, location) {
    db.run(
        "INSERT INTO tournaments(name, location) VALUES(?, ?)",
        [name, location],
        function(err) {
            if (err) {
                console.log(err.message);
            } else {
                console.log("Tournament Added Successfully");
            }
        }
    );
}

// View Tournament
function viewTournament() {
    db.all("SELECT * FROM tournaments", [], (err, rows) => {
        if (err) {
            console.log(err.message);
            return;
        }

        console.table(rows);
    });
}

// Update Tournament
function updateTournament(id, name, location) {
    db.run(
        "UPDATE tournaments SET name=?, location=? WHERE id=?",
        [name, location, id],
        function(err) {
            if (err) {
                console.log(err.message);
            } else {
                console.log("Tournament Updated Successfully");
            }
        }
    );
}

// Delete Tournament
function deleteTournament(id) {
    db.run(
        "DELETE FROM tournaments WHERE id=?",
        [id],
        function(err) {
            if (err) {
                console.log(err.message);
            } else {
                console.log("Tournament Deleted Successfully");
            }
        }
    );
}
// Add Player to Tournament
function addPlayerToTournament(tournamentId, playerId) {

    db.run(
        "INSERT INTO tournament_players(tournament_id, player_id) VALUES(?, ?)",
        [tournamentId, playerId],
        function(err){

            if(err){
                console.log(err.message);
            }
            else{
                console.log("Player Added To Tournament");
            }

        }
    );

}

// View Players of Tournament
function viewTournamentPlayers(tournamentId){

    const sql = `
    SELECT players.id, players.name, players.age, players.rating
    FROM tournament_players
    JOIN players
    ON tournament_players.player_id = players.id
    WHERE tournament_players.tournament_id = ?
    `;

    db.all(sql,[tournamentId],(err,rows)=>{

        if(err){
            console.log(err.message);
            return;
        }

        console.table(rows);

    });

}

module.exports = {
    addTournament,
    viewTournament,
    updateTournament,
    deleteTournament,
    addPlayerToTournament,
    viewTournamentPlayers
};


