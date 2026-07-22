import pkg from "pg";

const { Pool } = pkg;

const pool = new Pool({
    user: process.env.DB_USER || "postgres",
    host: process.env.DB_HOST || "localhost",
    database: process.env.DB_NAME || "chess",
    password: process.env.DB_PASSWORD || "postgres123",
    port: process.env.DB_PORT || 5432,
});

// Initialize database schema
export async function initializeDatabase() {
    try {
        // Drop existing tables if they exist (in correct order)
        await pool.query(`
            DROP TABLE IF EXISTS matches CASCADE;
            DROP TABLE IF EXISTS tournament_players CASCADE;
            DROP TABLE IF EXISTS tournaments CASCADE;
            DROP TABLE IF EXISTS players CASCADE;
        `);

        // Create tables one at a time
        await pool.query(`
            CREATE TABLE IF NOT EXISTS players (
                id SERIAL PRIMARY KEY,
                name VARCHAR(255) NOT NULL UNIQUE,
                email VARCHAR(255) UNIQUE,
                elo_rating INTEGER DEFAULT 1200,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        `);

        await pool.query(`
            CREATE TABLE IF NOT EXISTS tournaments (
                id SERIAL PRIMARY KEY,
                name VARCHAR(255) NOT NULL,
                description TEXT,
                status VARCHAR(50) DEFAULT 'draft',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                started_at TIMESTAMP,
                ended_at TIMESTAMP
            );
        `);

        await pool.query(`
            CREATE TABLE IF NOT EXISTS tournament_players (
                id SERIAL PRIMARY KEY,
                tournament_id INTEGER NOT NULL,
                player_id INTEGER NOT NULL,
                FOREIGN KEY (tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
                FOREIGN KEY (player_id) REFERENCES players(id) ON DELETE CASCADE,
                UNIQUE(tournament_id, player_id)
            );
        `);

        await pool.query(`
            CREATE TABLE IF NOT EXISTS matches (
                id SERIAL PRIMARY KEY,
                tournament_id INTEGER NOT NULL,
                player1_id INTEGER NOT NULL,
                player2_id INTEGER NOT NULL,
                winner_id INTEGER,
                round INTEGER,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                completed_at TIMESTAMP,
                FOREIGN KEY (tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
                FOREIGN KEY (player1_id) REFERENCES players(id),
                FOREIGN KEY (player2_id) REFERENCES players(id),
                FOREIGN KEY (winner_id) REFERENCES players(id)
            );
        `);

        // Create indexes
        await pool.query(`
            CREATE INDEX IF NOT EXISTS idx_tournament_players_tournament_id ON tournament_players(tournament_id);
        `);

        await pool.query(`
            CREATE INDEX IF NOT EXISTS idx_matches_tournament_id ON matches(tournament_id);
        `);

        await pool.query(`
            CREATE INDEX IF NOT EXISTS idx_matches_completed ON matches(completed_at);
        `);

        console.log("Database schema initialized successfully");
    } catch (err) {
        console.error("Error initializing database:", err);
    }
}

// Player operations
export async function getPlayers() {
    const result = await pool.query("SELECT * FROM players ORDER BY name ASC");
    return result.rows;
}

export async function getPlayer(id) {
    const result = await pool.query("SELECT * FROM players WHERE id = $1", [id]);
    return result.rows[0];
}

export async function createPlayer(name, email) {
    const result = await pool.query(
        "INSERT INTO players (name, email) VALUES ($1, $2) RETURNING *",
        [name, email]
    );
    return result.rows[0];
}

export async function updatePlayer(id, name, email) {
    const result = await pool.query(
        "UPDATE players SET name = $1, email = $2 WHERE id = $3 RETURNING *",
        [name, email, id]
    );
    return result.rows[0];
}

export async function deletePlayer(id) {
    await pool.query("DELETE FROM players WHERE id = $1", [id]);
}

// Tournament operations
export async function getTournaments() {
    const result = await pool.query(
        "SELECT * FROM tournaments ORDER BY created_at DESC"
    );
    return result.rows;
}

export async function getTournament(id) {
    const result = await pool.query("SELECT * FROM tournaments WHERE id = $1", [id]);
    return result.rows[0];
}

export async function createTournament(name, description) {
    const result = await pool.query(
        "INSERT INTO tournaments (name, description, status) VALUES ($1, $2, 'draft') RETURNING *",
        [name, description]
    );
    return result.rows[0];
}

export async function updateTournament(id, name, description) {
    const result = await pool.query(
        "UPDATE tournaments SET name = $1, description = $2 WHERE id = $3 RETURNING *",
        [name, description, id]
    );
    return result.rows[0];
}

export async function deleteTournament(id) {
    await pool.query("DELETE FROM tournaments WHERE id = $1", [id]);
}

export async function startTournament(id) {
    const result = await pool.query(
        "UPDATE tournaments SET status = 'active', started_at = CURRENT_TIMESTAMP WHERE id = $1 RETURNING *",
        [id]
    );
    return result.rows[0];
}

export async function completeTournament(id) {
    const result = await pool.query(
        "UPDATE tournaments SET status = 'completed', ended_at = CURRENT_TIMESTAMP WHERE id = $1 RETURNING *",
        [id]
    );
    return result.rows[0];
}

// Tournament player operations
export async function getTournamentPlayers(tournamentId) {
    const result = await pool.query(
        `SELECT p.* FROM players p
         JOIN tournament_players tp ON p.id = tp.player_id
         WHERE tp.tournament_id = $1
         ORDER BY p.name ASC`,
        [tournamentId]
    );
    return result.rows;
}

export async function addPlayerToTournament(tournamentId, playerId) {
    const result = await pool.query(
        "INSERT INTO tournament_players (tournament_id, player_id) VALUES ($1, $2) RETURNING *",
        [tournamentId, playerId]
    );
    return result.rows[0];
}

export async function removePlayerFromTournament(tournamentId, playerId) {
    await pool.query(
        "DELETE FROM tournament_players WHERE tournament_id = $1 AND player_id = $2",
        [tournamentId, playerId]
    );
}

// Match operations
export async function getTournamentMatches(tournamentId) {
    const result = await pool.query(
        `SELECT m.*, p1.name as player1_name, p2.name as player2_name, pw.name as winner_name
         FROM matches m
         LEFT JOIN players p1 ON m.player1_id = p1.id
         LEFT JOIN players p2 ON m.player2_id = p2.id
         LEFT JOIN players pw ON m.winner_id = pw.id
         WHERE m.tournament_id = $1
         ORDER BY m.round ASC, m.created_at ASC`,
        [tournamentId]
    );
    return result.rows;
}

export async function createMatch(tournamentId, player1Id, player2Id, round) {
    const result = await pool.query(
        `INSERT INTO matches (tournament_id, player1_id, player2_id, round)
         VALUES ($1, $2, $3, $4) RETURNING *`,
        [tournamentId, player1Id, player2Id, round]
    );
    return result.rows[0];
}

export async function updateMatchWinner(matchId, winnerId) {
    const result = await pool.query(
        "UPDATE matches SET winner_id = $1, completed_at = CURRENT_TIMESTAMP WHERE id = $2 RETURNING *",
        [winnerId, matchId]
    );
    return result.rows[0];
}

export async function generateRandomMatches(tournamentId, round) {
    const players = await getTournamentPlayers(tournamentId);
    
    if (players.length < 2) {
        throw new Error("Tournament must have at least 2 players");
    }

    // Filter out players who already have matches in this round
    const existingMatches = await pool.query(
        "SELECT DISTINCT player1_id, player2_id FROM matches WHERE tournament_id = $1 AND round = $2",
        [tournamentId, round]
    );

    const playedPairs = new Set();
    existingMatches.rows.forEach(m => {
        playedPairs.add(JSON.stringify(m));
    });

    const availablePlayers = players.filter(p => {
        const hasMatch = existingMatches.rows.some(
            m => (m.player1_id === p.id || m.player2_id === p.id)
        );
        return !hasMatch;
    });

    const matches = [];
    const shuffled = [...availablePlayers].sort(() => Math.random() - 0.5);

    for (let i = 0; i < shuffled.length - 1; i += 2) {
        const match = await createMatch(
            tournamentId,
            shuffled[i].id,
            shuffled[i + 1].id,
            round
        );
        matches.push(match);
    }

    return matches;
}

// Rankings operations
export async function getTournamentRankings(tournamentId) {
    const result = await pool.query(
        `SELECT 
            p.id,
            p.name,
            COUNT(CASE WHEN m.winner_id = p.id THEN 1 END) as wins,
            COUNT(m.id) as total_matches,
            COUNT(CASE WHEN m.winner_id = p.id THEN 1 END) as points
         FROM players p
         JOIN tournament_players tp ON p.id = tp.player_id
         LEFT JOIN matches m ON (m.player1_id = p.id OR m.player2_id = p.id) 
             AND m.tournament_id = $1 AND m.winner_id IS NOT NULL
         WHERE tp.tournament_id = $1
         GROUP BY p.id, p.name
         ORDER BY points DESC, total_matches DESC`,
        [tournamentId]
    );
    return result.rows;
}

export async function getTopThreeRankings(tournamentId) {
    const rankings = await getTournamentRankings(tournamentId);
    return rankings.slice(0, 3);
}

export default pool;