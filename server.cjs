const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;

const dbConfig = {
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'chess'
};

let pool;

// Auto-bootstrap and connect to database
async function initDb() {
  try {
    // 1. Establish connection without database name first to create it if it doesn't exist
    const connection = await mysql.createConnection({
      host: dbConfig.host,
      user: dbConfig.user,
      password: dbConfig.password
    });
    await connection.query(`CREATE DATABASE IF NOT EXISTS \`${dbConfig.database}\``);
    await connection.end();

    // 2. Establish connection pool with selected database
    pool = mysql.createPool({
      ...dbConfig,
      waitForConnections: true,
      connectionLimit: 10,
      queueLimit: 0
    });

    // 3. Create Tables
    await pool.query(`
      CREATE TABLE IF NOT EXISTS \`players\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`name\` VARCHAR(255) NOT NULL UNIQUE,
        \`rating\` INT DEFAULT 1200,
        \`wins\` INT DEFAULT 0,
        \`losses\` INT DEFAULT 0,
        \`draws\` INT DEFAULT 0,
        \`createdAt\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      ) ENGINE=InnoDB;
    `);

    await pool.query(`
      CREATE TABLE IF NOT EXISTS \`tournaments\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`name\` VARCHAR(255) NOT NULL,
        \`date\` DATE NOT NULL,
        \`status\` VARCHAR(50) DEFAULT 'draft',
        \`currentRound\` INT DEFAULT 0,
        \`totalRounds\` INT DEFAULT 3
      ) ENGINE=InnoDB;
    `);

    await pool.query(`
      CREATE TABLE IF NOT EXISTS \`tournament_players\` (
        \`tournamentId\` INT NOT NULL,
        \`playerId\` INT NOT NULL,
        PRIMARY KEY (\`tournamentId\`, \`playerId\`),
        FOREIGN KEY (\`tournamentId\`) REFERENCES \`tournaments\`(\`id\`) ON DELETE CASCADE,
        FOREIGN KEY (\`playerId\`) REFERENCES \`players\`(\`id\`) ON DELETE CASCADE
      ) ENGINE=InnoDB;
    `);

    await pool.query(`
      CREATE TABLE IF NOT EXISTS \`matches\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`tournamentId\` INT NOT NULL,
        \`round\` INT NOT NULL,
        \`player1Id\` INT NOT NULL,
        \`player2Id\` INT NULL,
        \`result\` VARCHAR(50) NULL,
        FOREIGN KEY (\`tournamentId\`) REFERENCES \`tournaments\`(\`id\`) ON DELETE CASCADE,
        FOREIGN KEY (\`player1Id\`) REFERENCES \`players\`(\`id\`) ON DELETE CASCADE,
        FOREIGN KEY (\`player2Id\`) REFERENCES \`players\`(\`id\`) ON DELETE CASCADE
      ) ENGINE=InnoDB;
    `);

    // 4. Seed database if empty
    const [rows] = await pool.query('SELECT COUNT(*) AS count FROM players');
    if (rows[0].count === 0) {
      const seedData = [
        ['Magnus Carlsen', 2882],
        ['Hikaru Nakamura', 2875],
        ['Garry Kasparov', 2851],
        ['Viswanathan Anand', 2790],
        ['Bobby Fischer', 2785],
        ['Judit Polgár', 2735],
        ['Ding Liren', 2780],
        ['Fabiano Caruana', 2804]
      ];
      await pool.query('INSERT INTO players (name, rating) VALUES ?', [seedData]);
      console.log('Database tables bootstrapped and seeded with Grandmasters.');
    } else {
      console.log('Database connected successfully.');
    }
  } catch (err) {
    console.error('Database connection / bootstrap failed. Please verify that MySQL (XAMPP/WAMP) is running on port 3306.', err.message);
  }
}

// REST API Routes

// ---- 👥 Players API ----

// GET: All players ordered by rating (desc) then name (asc)
app.get('/api/players', async (req, res) => {
  try {
    const [players] = await pool.query('SELECT * FROM players ORDER BY rating DESC, name ASC');
    res.json(players);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST: Add new player
app.post('/api/players', async (req, res) => {
  const { name, rating } = req.body;
  if (!name || !name.trim()) {
    return res.status(400).json({ error: 'Player name is required.' });
  }
  const cleanName = name.trim();
  const startRating = Math.max(100, Math.min(4000, Number(rating) || 1200));

  try {
    // Check uniqueness
    const [existing] = await pool.query('SELECT id FROM players WHERE name = ?', [cleanName]);
    if (existing.length > 0) {
      return res.status(400).json({ error: 'A player with this name already exists.' });
    }

    const [result] = await pool.query('INSERT INTO players (name, rating) VALUES (?, ?)', [cleanName, startRating]);
    res.status(201).json({ id: result.insertId, name: cleanName, rating: startRating, wins: 0, losses: 0, draws: 0 });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// PUT: Edit player
app.put('/api/players/:id', async (req, res) => {
  const { id } = req.params;
  const { name, rating } = req.body;
  if (!name || !name.trim()) {
    return res.status(400).json({ error: 'Player name is required.' });
  }
  const cleanName = name.trim();
  const editRating = Math.max(100, Math.min(4000, Number(rating) || 1200));

  try {
    // Check duplicate name excluding current player
    const [existing] = await pool.query('SELECT id FROM players WHERE name = ? AND id != ?', [cleanName, id]);
    if (existing.length > 0) {
      return res.status(400).json({ error: 'Another player already has this name.' });
    }

    await pool.query('UPDATE players SET name = ?, rating = ? WHERE id = ?', [cleanName, editRating, id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// DELETE: Remove player
app.delete('/api/players/:id', async (req, res) => {
  const { id } = req.params;
  try {
    await pool.query('DELETE FROM players WHERE id = ?', [id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---- ⚔️ Tournaments API ----

// GET: All tournaments with counts
app.get('/api/tournaments', async (req, res) => {
  try {
    const query = `
      SELECT t.*, COUNT(tp.playerId) AS player_count 
      FROM tournaments t 
      LEFT JOIN tournament_players tp ON t.id = tp.tournamentId 
      GROUP BY t.id 
      ORDER BY t.date DESC, t.id DESC
    `;
    const [tournaments] = await pool.query(query);
    // Format response to map naming conventions
    const formatted = tournaments.map(t => ({
      id: t.id,
      name: t.name,
      date: t.date.toISOString().split('T')[0], // yyyy-mm-dd format
      status: t.status,
      currentRound: t.currentRound,
      totalRounds: t.totalRounds,
      players: []
    }));
    res.json(formatted);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST: Add new tournament
app.post('/api/tournaments', async (req, res) => {
  const { name, date, totalRounds } = req.body;
  if (!name || !name.trim()) {
    return res.status(400).json({ error: 'Tournament name is required.' });
  }
  const tRounds = Math.max(1, Number(totalRounds) || 3);
  const tDate = date || new Date().toISOString().split('T')[0];

  try {
    const [result] = await pool.query(
      'INSERT INTO tournaments (name, date, totalRounds, status, currentRound) VALUES (?, ?, ?, "draft", 0)',
      [name.trim(), tDate, tRounds]
    );
    res.status(201).json({ id: result.insertId, name: name.trim(), date: tDate, totalRounds: tRounds, status: 'draft', currentRound: 0, players: [] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// PUT: Edit tournament details
app.put('/api/tournaments/:id', async (req, res) => {
  const { id } = req.params;
  const { name, date } = req.body;
  if (!name || !name.trim()) {
    return res.status(400).json({ error: 'Tournament name is required.' });
  }

  try {
    await pool.query('UPDATE tournaments SET name = ?, date = ? WHERE id = ?', [name.trim(), date, id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// DELETE: Remove tournament
app.delete('/api/tournaments/:id', async (req, res) => {
  const { id } = req.params;
  try {
    await pool.query('DELETE FROM tournaments WHERE id = ?', [id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET: Individual tournament details
app.get('/api/tournaments/:id', async (req, res) => {
  const { id } = req.params;
  try {
    // 1. Get Details
    const [details] = await pool.query('SELECT * FROM tournaments WHERE id = ?', [id]);
    if (details.length === 0) {
      return res.status(404).json({ error: 'Tournament not found' });
    }
    const t = details[0];
    t.date = t.date.toISOString().split('T')[0];

    // 2. Get Enrolled Player IDs
    const [players] = await pool.query('SELECT playerId FROM tournament_players WHERE tournamentId = ?', [id]);
    t.players = players.map(row => row.playerId);

    // 3. Get All Matches (with player names and ratings)
    const matchesQuery = `
      SELECT m.*, 
             p1.name AS player1Name, p1.rating AS player1Rating,
             p2.name AS player2Name, p2.rating AS player2Rating
      FROM matches m
      JOIN players p1 ON m.player1Id = p1.id
      LEFT JOIN players p2 ON m.player2Id = p2.id
      WHERE m.tournamentId = ?
    `;
    const [matches] = await pool.query(matchesQuery);

    // Filter pairings and historic completed matches
    t.pairings = matches.filter(m => m.round === t.currentRound);
    t.matches = matches.filter(m => m.round < t.currentRound || t.status === 'completed');

    res.json(t);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST: Save roster players to a draft tournament
app.post('/api/tournaments/:id/players', async (req, res) => {
  const { id } = req.params;
  const { playerIds } = req.body;

  try {
    await pool.query('DELETE FROM tournament_players WHERE tournamentId = ?', [id]);

    if (playerIds && playerIds.length > 0) {
      const values = playerIds.map(pId => [id, pId]);
      await pool.query('INSERT INTO tournament_players (tournamentId, playerId) VALUES ?', [values]);
    }
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST: Start a tournament
app.post('/api/tournaments/:id/start', async (req, res) => {
  const { id } = req.params;
  try {
    await pool.query('UPDATE tournaments SET status = "active", currentRound = 1 WHERE id = ?', [id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST: Generate random pairings for current round
app.post('/api/tournaments/:id/pairings', async (req, res) => {
  const { id } = req.params;
  try {
    const [details] = await pool.query('SELECT status, currentRound FROM tournaments WHERE id = ?', [id]);
    if (details.length === 0) return res.status(404).json({ error: 'Tournament not found' });
    const { status, currentRound } = details[0];

    if (status !== 'active') {
      return res.status(400).json({ error: 'Tournament must be active to generate pairings.' });
    }

    const [playersRow] = await pool.query('SELECT playerId FROM tournament_players WHERE tournamentId = ?', [id]);
    const playerIds = playersRow.map(row => row.playerId);

    if (playerIds.length < 2) {
      return res.status(400).json({ error: 'Tournament requires at least 2 players.' });
    }

    const shuffled = [...playerIds];
    for (let i = shuffled.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]];
    }

    const insertValues = [];
    for (let i = 0; i < shuffled.length; i += 2) {
      if (i + 1 < shuffled.length) {
        insertValues.push([id, currentRound, shuffled[i], shuffled[i + 1], null]);
      } else {
        insertValues.push([id, currentRound, shuffled[i], null, 'bye']);
      }
    }

    await pool.query('INSERT INTO matches (tournamentId, round, player1Id, player2Id, result) VALUES ?', [insertValues]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// PUT: Record result of a single match
app.put('/api/matches/:matchId', async (req, res) => {
  const { matchId } = req.params;
  const { result } = req.body;
  try {
    await pool.query('UPDATE matches SET result = ? WHERE id = ?', [result, matchId]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST: Simulate all unresolved matches in current round
app.post('/api/tournaments/:id/simulate-round', async (req, res) => {
  const { id } = req.params;
  try {
    const [details] = await pool.query('SELECT currentRound FROM tournaments WHERE id = ?', [id]);
    const { currentRound } = details[0];

    const [matches] = await pool.query(
      'SELECT m.id, m.player1Id, m.player2Id, p1.rating AS p1Rating, p2.rating AS p2Rating ' +
      'FROM matches m ' +
      'JOIN players p1 ON m.player1Id = p1.id ' +
      'JOIN players p2 ON m.player2Id = p2.id ' +
      'WHERE m.tournamentId = ? AND m.round = ? AND m.result IS NULL',
      [id, currentRound]
    );

    for (const match of matches) {
      const ratingDiff = match.p2Rating - match.p1Rating;
      const expectedP1 = 1 / (1 + Math.pow(10, ratingDiff / 400));
      const drawProb = 0.22;
      const winProbP1 = expectedP1 * (1 - drawProb);
      
      const rand = Math.random();
      let result = 'draw';
      if (rand < winProbP1) {
        result = 'player1';
      } else if (rand < winProbP1 + drawProb) {
        result = 'draw';
      } else {
        result = 'player2';
      }

      await pool.query('UPDATE matches SET result = ? WHERE id = ?', [result, match.id]);
    }

    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST: Advance round or complete tournament
app.post('/api/tournaments/:id/advance', async (req, res) => {
  const { id } = req.params;
  try {
    const [tRows] = await pool.query('SELECT * FROM tournaments WHERE id = ?', [id]);
    const t = tRows[0];

    const [pending] = await pool.query(
      'SELECT id FROM matches WHERE tournamentId = ? AND round = ? AND result IS NULL',
      [id, t.currentRound]
    );
    if (pending.length > 0) {
      return res.status(400).json({ error: 'Please resolve all matches in the current round first.' });
    }

    const isLastRound = t.currentRound >= t.totalRounds;

    if (isLastRound) {
      const [matches] = await pool.query(
        'SELECT m.*, p1.rating AS p1Rating, p2.rating AS p2Rating ' +
        'FROM matches m ' +
        'JOIN players p1 ON m.player1Id = p1.id ' +
        'LEFT JOIN players p2 ON m.player2Id = p2.id ' +
        'WHERE m.tournamentId = ?',
        [id]
      );

      const [playersRow] = await pool.query('SELECT playerId FROM tournament_players WHERE tournamentId = ?', [id]);
      const enrolledPlayerIds = playersRow.map(row => row.playerId);

      if (enrolledPlayerIds.length > 0) {
        const [profiles] = await pool.query('SELECT * FROM players WHERE id IN (?)', [enrolledPlayerIds]);
        const playersMap = {};
        profiles.forEach(p => {
          playersMap[p.id] = { ...p, addWins: 0, addLosses: 0, addDraws: 0, delta: 0 };
        });

        matches.forEach(m => {
          const p1 = playersMap[m.player1Id];
          const p2 = playersMap[m.player2Id];

          if (m.result === 'bye') {
            if (p1) { p1.addWins += 1; }
          } else {
            if (!p1 || !p2) return;

            const myRating = p1.rating;
            const oppRating = p2.rating;
            
            const expectedP1 = 1 / (1 + Math.pow(10, (oppRating - myRating) / 400));
            const expectedP2 = 1 - expectedP1;

            const K_FACTOR = 32;

            if (m.result === 'player1') {
              p1.addWins += 1;
              p2.addLosses += 1;
              p1.delta += K_FACTOR * (1 - expectedP1);
              p2.delta += K_FACTOR * (0 - expectedP2);
            } else if (m.result === 'player2') {
              p2.addWins += 1;
              p1.addLosses += 1;
              p1.delta += K_FACTOR * (0 - expectedP1);
              p2.delta += K_FACTOR * (1 - expectedP2);
            } else if (m.result === 'draw') {
              p1.addDraws += 1;
              p2.addDraws += 1;
              p1.delta += K_FACTOR * (0.5 - expectedP1);
              p2.delta += K_FACTOR * (0.5 - expectedP2);
            }
          }
        });

        for (const pId of enrolledPlayerIds) {
          const p = playersMap[pId];
          if (!p) continue;
          const newRating = Math.max(100, Math.min(4000, Math.round(p.rating + p.delta)));
          await pool.query(
            'UPDATE players SET rating = ?, wins = wins + ?, losses = losses + ?, draws = draws + ? WHERE id = ?',
            [newRating, p.addWins, p.addLosses, p.addDraws, pId]
          );
        }
      }

      await pool.query('UPDATE tournaments SET status = "completed" WHERE id = ?', [id]);
    } else {
      await pool.query('UPDATE tournaments SET currentRound = currentRound + 1 WHERE id = ?', [id]);
    }

    res.json({ success: true, completed: isLastRound });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Start Web Server
initDb().then(() => {
  app.listen(PORT, () => {
    console.log(`Backend server is running on http://localhost:${PORT}`);
  });
});
