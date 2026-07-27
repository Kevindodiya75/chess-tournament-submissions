const express=require('express');
const cors=require('cors');
const {DatabaseSync} = require('node:sqlite');
const app=express();
app.use(cors());
app.use(express.json());
const db=new DatabaseSync('tournament.db');
db.exec(`
  CREATE TABLE IF NOT EXISTS players (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    rating INTEGER DEFAULT 1200
  )
`);
db.exec(`
  CREATE TABLE IF NOT EXISTS tournaments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    date TEXT,
    status TEXT DEFAULT 'upcoming'
  )
`);

db.exec(`
  CREATE TABLE IF NOT EXISTS tournament_players (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tournament_id INTEGER NOT NULL,
    player_id INTEGER NOT NULL,
    FOREIGN KEY (tournament_id) REFERENCES tournaments(id),
    FOREIGN KEY (player_id) REFERENCES players(id)
  )
`);
db.exec(`
  CREATE TABLE IF NOT EXISTS matches (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tournament_id INTEGER NOT NULL,
    player1_id INTEGER NOT NULL,
    player2_id INTEGER NOT NULL,
    winner_id INTEGER,
    FOREIGN KEY (tournament_id) REFERENCES tournaments(id),
    FOREIGN KEY (player1_id) REFERENCES players(id),
    FOREIGN KEY (player2_id) REFERENCES players(id),
    FOREIGN KEY (winner_id) REFERENCES players(id)
  )
`);

function shuffleArray(array) {
    for (let i = array.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [array[i], array[j]] = [array[j], array[i]];
    }
    return array;
}

app.get('/players',(req,res)=>{
    const players = db.prepare('SELECT * FROM players').all();
    res.json(players);
});

app.post('/players', (req, res) => {
    const { name, rating } = req.body;
    const stmt = db.prepare('INSERT INTO players (name, rating) VALUES (?,?)');
    stmt.run(name, rating);
    res.json({ message: 'Player added successfully' });
});

app.put('/players/:id', (req, res) => {
    const { id } = req.params;
    const { name, rating } = req.body;
    const stmt = db.prepare('UPDATE players SET name = ?, rating = ? WHERE id = ?');
    stmt.run(name, rating, id);
    res.json({ message: 'Player updated successfully' });
});

app.delete('/players/:id', (req, res) => {
    const { id } = req.params;
    const stmt = db.prepare('DELETE FROM players WHERE id = ?');
    stmt.run(id);
    res.json({ message: 'Player deleted successfully' });
});

app.get('/tournaments', (req, res) => {
    const tournaments = db.prepare('SELECT * FROM tournaments').all();
    res.json(tournaments);
});

app.post('/tournaments', (req, res) => {
    const { name, date } = req.body;
    const stmt = db.prepare('INSERT INTO tournaments (name, date) VALUES (?, ?)');
    stmt.run(name, date);
    res.json({ message: 'Tournament created successfully' });
});

app.put('/tournaments/:id', (req, res) => {
    const { id } = req.params;
    const { name, date, status } = req.body;
    const stmt = db.prepare('UPDATE tournaments SET name = ?, date = ?, status = ? WHERE id = ?');
    stmt.run(name, date, status, id);
    res.json({ message: 'Tournament updated successfully' });
});

app.delete('/tournaments/:id', (req, res) => {
    const { id } = req.params;
    const stmt = db.prepare('DELETE FROM tournaments WHERE id = ?');
    stmt.run(id);
    res.json({ message: 'Tournament deleted successfully' });
});

app.post('/tournaments/:id/players', (req, res) => {
    const { id } = req.params;
    const { playerId } = req.body;
    const stmt = db.prepare('INSERT INTO tournament_players (tournament_id, player_id) VALUES (?, ?)');
    stmt.run(id, playerId);
    res.json({ message: 'Player added to tournament' });
});

app.post('/tournaments/:id/generate-matches', (req, res) => {
    const { id } = req.params;

    const players = db.prepare(`
        SELECT players.id, players.name 
        FROM tournament_players 
        JOIN players ON tournament_players.player_id = players.id 
        WHERE tournament_players.tournament_id = ?
    `).all(id);

    const shuffled = shuffleArray(players);

    for (let i = 0; i < shuffled.length; i += 2) {
        const player1 = shuffled[i];
        const player2 = shuffled[i + 1];
        const winner = Math.random() < 0.5 ? player1 : player2;

        const stmt = db.prepare('INSERT INTO matches (tournament_id, player1_id, player2_id, winner_id) VALUES (?, ?, ?, ?)');
        stmt.run(id, player1.id, player2.id, winner.id);
    }

    res.json({ message: 'Matches generated' });
});
app.get('/tournaments/:id/matches', (req, res) => {
    const { id } = req.params;
    const matches = db.prepare('SELECT * FROM matches WHERE tournament_id = ?').all(id);
    res.json(matches);
});
app.get('/tournaments/:id/rankings', (req, res) => {
    const { id } = req.params;
    
    const rankings = db.prepare(`
        SELECT players.id, players.name, COUNT(matches.winner_id) as wins
        FROM players
        JOIN matches ON matches.winner_id = players.id
        WHERE matches.tournament_id = ?
        GROUP BY players.id
        ORDER BY wins DESC
        LIMIT 3
    `).all(id);
    
    res.json(rankings);
});

app.get('/',(req,res)=>{
    res.send('Chess Tournament API running');
});

const PORT=3001;
app.listen(PORT,()=>console.log(`Server running on port ${PORT}`));