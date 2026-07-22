const db = require("./database");

// Add Player
function addPlayer(name, age, rating) {
    db.run(
        "INSERT INTO players(name, age, rating) VALUES (?, ?, ?)",
        [name, age, rating],
        function (err) {
            if (err) {
                console.log(err.message);
            } else {
                console.log("Player Added Successfully");
            }
        }
    );
}

// View Players
function viewPlayers() {
    db.all("SELECT * FROM players", [], (err, rows) => {
        if (err) {
            console.log(err.message);
            return;
        }

        console.table(rows);
    });
}

// Update Player
function updatePlayer(id, name, age, rating) {
    db.run(
        "UPDATE players SET name=?, age=?, rating=? WHERE id=?",
        [name, age, rating, id],
        function (err) {
            if (err) {
                console.log(err.message);
            } else {
                console.log("Player Updated");
            }
        }
    );
}

// Delete Player
function deletePlayer(id) {
    db.run(
        "DELETE FROM players WHERE id=?",
        [id],
        function (err) {
            if (err) {
                console.log(err.message);
            } else {
                console.log("Player Deleted");
            }
        }
    );
}

module.exports = {
    addPlayer,
    viewPlayers,
    updatePlayer,
    deletePlayer
};