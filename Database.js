const sqlite3 = require('sqlite3').verbose();

const db = new sqlite3.Database('chess.db', (err) => {
    if (err) {
        console.log(err.message);
    } else {
        console.log("Database Connected");
    }
});

db.serialize(() => {

db.run(`
CREATE TABLE IF NOT EXISTS players(
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT,
age INTEGER,
rating INTEGER
)
`);

db.run(`
CREATE TABLE IF NOT EXISTS tournaments(
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT,
location TEXT
)
`);

db.run(`
CREATE TABLE IF NOT EXISTS tournament_players(
id INTEGER PRIMARY KEY AUTOINCREMENT,
tournament_id INTEGER,
player_id INTEGER
)
`);

db.run(`
CREATE TABLE IF NOT EXISTS matches(
id INTEGER PRIMARY KEY AUTOINCREMENT,
tournament_id INTEGER,
player1 INTEGER,
player2 INTEGER,
winner INTEGER
)
`);

});

module.exports=db;