import initSqlJs from 'sql.js/dist/sql-wasm-browser.js';

let SQL = null;
let db = null;
let initPromise = null;

const DB_NAME = 'ChessTournamentDB';
const STORE_NAME = 'data';
const KEY = 'sqlite';

const schema = `
  PRAGMA foreign_keys = ON;

  CREATE TABLE IF NOT EXISTS players (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    rating INTEGER DEFAULT 1500,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS tournaments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    date TEXT,
    status TEXT DEFAULT 'pending',
    champion_id INTEGER,
    runner_up_id INTEGER,
    third_place_id INTEGER,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (champion_id) REFERENCES players(id) ON DELETE SET NULL,
    FOREIGN KEY (runner_up_id) REFERENCES players(id) ON DELETE SET NULL,
    FOREIGN KEY (third_place_id) REFERENCES players(id) ON DELETE SET NULL
  );

  CREATE TABLE IF NOT EXISTS tournament_players (
    tournament_id INTEGER NOT NULL,
    player_id INTEGER NOT NULL,
    PRIMARY KEY (tournament_id, player_id),
    FOREIGN KEY (tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
    FOREIGN KEY (player_id) REFERENCES players(id) ON DELETE CASCADE
  );

  CREATE TABLE IF NOT EXISTS tournament_matches (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tournament_id INTEGER NOT NULL,
    round INTEGER NOT NULL,
    player1_id INTEGER,
    player2_id INTEGER,
    winner_id INTEGER,
    is_consolation INTEGER DEFAULT 0,
    played_at TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
    FOREIGN KEY (player1_id) REFERENCES players(id) ON DELETE SET NULL,
    FOREIGN KEY (player2_id) REFERENCES players(id) ON DELETE SET NULL,
    FOREIGN KEY (winner_id) REFERENCES players(id) ON DELETE SET NULL
  );
`;

function openIndexedDB() {
  return new Promise((resolve, reject) => {
    const request = indexedDB.open(DB_NAME, 1);
    request.onupgradeneeded = (e) => {
      const idb = e.target.result;
      if (!idb.objectStoreNames.contains(STORE_NAME)) {
        idb.createObjectStore(STORE_NAME);
      }
    };
    request.onsuccess = (e) => resolve(e.target.result);
    request.onerror = (e) => reject(e.target.error);
  });
}

async function loadFromIndexedDB() {
  const idb = await openIndexedDB();
  return new Promise((resolve, reject) => {
    const tx = idb.transaction(STORE_NAME, 'readonly');
    const store = tx.objectStore(STORE_NAME);
    const req = store.get(KEY);
    req.onsuccess = () => resolve(req.result || null);
    req.onerror = () => reject(req.error);
  });
}

export async function saveDB() {
  if (!db) return;
  const data = db.export();
  const idb = await openIndexedDB();
  return new Promise((resolve, reject) => {
    const tx = idb.transaction(STORE_NAME, 'readwrite');
    const store = tx.objectStore(STORE_NAME);
    const req = store.put(data, KEY);
    req.onsuccess = () => resolve();
    req.onerror = () => reject(req.error);
  });
}

export async function initDB() {
  if (initPromise) return initPromise;
  initPromise = (async () => {
    SQL = await initSqlJs({
      locateFile: (file, scriptDirectory) => {
        const base = scriptDirectory || window.location.href;
        return new URL('../' + file, base).href;
      }
    });
    const saved = await loadFromIndexedDB();
    if (saved) {
      db = new SQL.Database(saved);
    } else {
      db = new SQL.Database();
      db.exec(schema);
      await saveDB();
    }
  })();
  return initPromise;
}

function run(sql, params = []) {
  const stmt = db.prepare(sql);
  stmt.run(params);
  stmt.free();
}

function all(sql, params = []) {
  const stmt = db.prepare(sql);
  stmt.bind(params);
  const rows = [];
  while (stmt.step()) {
    rows.push(stmt.getAsObject());
  }
  stmt.free();
  return rows;
}

function insert(sql, params = []) {
  run(sql, params);
  const result = db.exec('SELECT last_insert_rowid() AS id');
  if (result && result[0] && result[0].values && result[0].values[0]) {
    return result[0].values[0][0];
  }
  return null;
}

/* Players */

export function getPlayers() {
  return all('SELECT * FROM players ORDER BY name COLLATE NOCASE');
}

export async function addPlayer(name, rating) {
  await initDB();
  const id = insert('INSERT INTO players (name, rating) VALUES (?, ?)', [name.trim(), Number(rating) || 1500]);
  await saveDB();
  return id;
}

export async function updatePlayer(id, name, rating) {
  await initDB();
  run('UPDATE players SET name = ?, rating = ? WHERE id = ?', [name.trim(), Number(rating) || 1500, id]);
  await saveDB();
}

export async function deletePlayer(id) {
  await initDB();
  run('DELETE FROM players WHERE id = ?', [id]);
  await saveDB();
}

/* Tournaments */

export function getTournaments() {
  return all('SELECT * FROM tournaments ORDER BY date DESC, id DESC');
}

export function getTournament(id) {
  const rows = all('SELECT * FROM tournaments WHERE id = ?', [id]);
  return rows[0] || null;
}

export async function addTournament(name, date) {
  await initDB();
  const id = insert('INSERT INTO tournaments (name, date) VALUES (?, ?)', [name.trim(), date]);
  await saveDB();
  return id;
}

export async function updateTournament(id, name, date) {
  await initDB();
  run('UPDATE tournaments SET name = ?, date = ? WHERE id = ?', [name.trim(), date, id]);
  await saveDB();
}

export async function deleteTournament(id) {
  await initDB();
  run('DELETE FROM tournaments WHERE id = ?', [id]);
  await saveDB();
}

/* Tournament players */

export function getTournamentPlayers(tournamentId) {
  return all(`
    SELECT p.* FROM players p
    JOIN tournament_players tp ON tp.player_id = p.id
    WHERE tp.tournament_id = ?
    ORDER BY p.name COLLATE NOCASE
  `, [tournamentId]);
}

export function getAvailablePlayers(tournamentId) {
  return all(`
    SELECT * FROM players
    WHERE id NOT IN (
      SELECT player_id FROM tournament_players WHERE tournament_id = ?
    )
    ORDER BY name COLLATE NOCASE
  `, [tournamentId]);
}

export async function addTournamentPlayers(tournamentId, playerIds) {
  await initDB();
  for (const playerId of playerIds) {
    run('INSERT OR IGNORE INTO tournament_players (tournament_id, player_id) VALUES (?, ?)', [tournamentId, playerId]);
  }
  await saveDB();
}

export async function removeTournamentPlayer(tournamentId, playerId) {
  await initDB();
  run('DELETE FROM tournament_players WHERE tournament_id = ? AND player_id = ?', [tournamentId, playerId]);
  await saveDB();
}

export function getPlayerCount(tournamentId) {
  const rows = all('SELECT COUNT(*) AS count FROM tournament_players WHERE tournament_id = ?', [tournamentId]);
  return rows[0] ? rows[0].count : 0;
}

/* Matches */

export function getMatches(tournamentId) {
  return all(`
    SELECT
      m.*,
      p1.name AS player1_name,
      p2.name AS player2_name,
      w.name AS winner_name
    FROM tournament_matches m
    LEFT JOIN players p1 ON p1.id = m.player1_id
    LEFT JOIN players p2 ON p2.id = m.player2_id
    LEFT JOIN players w ON w.id = m.winner_id
    WHERE m.tournament_id = ?
    ORDER BY m.round, m.id
  `, [tournamentId]);
}

/* Tournament logic */

function shuffle(array) {
  for (let i = array.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [array[i], array[j]] = [array[j], array[i]];
  }
  return array;
}

function createMatch(tournamentId, round, player1, player2, winner, isConsolation = false) {
  return {
    tournament_id: tournamentId,
    round,
    player1_id: player1,
    player2_id: player2,
    winner_id: winner,
    is_consolation: isConsolation ? 1 : 0
  };
}

function runKnockout(active, round, tournamentId) {
  if (active.length === 1) {
    return { matches: [], champion: active[0], runnerUp: null, third: null };
  }

  if (active.length === 2) {
    const [p1, p2] = active;
    const winner = Math.random() < 0.5 ? p1 : p2;
    const loser = winner === p1 ? p2 : p1;
    const match = createMatch(tournamentId, round, p1, p2, winner);
    return { matches: [match], champion: winner, runnerUp: loser, third: null };
  }

  if (active.length === 3) {
    const shuffled = shuffle(active.slice());
    const p1 = shuffled[0];
    const p2 = shuffled[1];
    const bye = shuffled[2];
    const winner = Math.random() < 0.5 ? p1 : p2;
    const loser = winner === p1 ? p2 : p1;
    const semi = createMatch(tournamentId, round, p1, p2, winner);
    const finalWinner = Math.random() < 0.5 ? winner : bye;
    const finalLoser = finalWinner === winner ? bye : winner;
    const final = createMatch(tournamentId, round + 1, winner, bye, finalWinner);
    return { matches: [semi, final], champion: finalWinner, runnerUp: finalLoser, third: loser };
  }

  if (active.length === 4) {
    const shuffled = shuffle(active.slice());
    const semi1 = [shuffled[0], shuffled[1]];
    const semi2 = [shuffled[2], shuffled[3]];
    const w1 = Math.random() < 0.5 ? semi1[0] : semi1[1];
    const l1 = w1 === semi1[0] ? semi1[1] : semi1[0];
    const w2 = Math.random() < 0.5 ? semi2[0] : semi2[1];
    const l2 = w2 === semi2[0] ? semi2[1] : semi2[0];
    const semiMatches = [
      createMatch(tournamentId, round, semi1[0], semi1[1], w1),
      createMatch(tournamentId, round, semi2[0], semi2[1], w2)
    ];
    const finalWinner = Math.random() < 0.5 ? w1 : w2;
    const runnerUp = finalWinner === w1 ? w2 : w1;
    const thirdWinner = Math.random() < 0.5 ? l1 : l2;
    const final = createMatch(tournamentId, round + 1, w1, w2, finalWinner);
    const consolation = createMatch(tournamentId, round + 1, l1, l2, thirdWinner, true);
    return { matches: [...semiMatches, final, consolation], champion: finalWinner, runnerUp, third: thirdWinner };
  }

  const shuffled = shuffle(active.slice());
  const matches = [];
  const winners = [];
  for (let i = 0; i < shuffled.length - 1; i += 2) {
    const p1 = shuffled[i];
    const p2 = shuffled[i + 1];
    const winner = Math.random() < 0.5 ? p1 : p2;
    matches.push(createMatch(tournamentId, round, p1, p2, winner));
    winners.push(winner);
  }
  if (shuffled.length % 2 === 1) {
    const bye = shuffled[shuffled.length - 1];
    matches.push(createMatch(tournamentId, round, bye, null, bye));
    winners.push(bye);
  }
  const deeper = runKnockout(winners, round + 1, tournamentId);
  return {
    matches: [...matches, ...deeper.matches],
    champion: deeper.champion,
    runnerUp: deeper.runnerUp,
    third: deeper.third
  };
}

export async function startTournament(tournamentId) {
  await initDB();
  const players = getTournamentPlayers(tournamentId);
  if (players.length < 2) {
    throw new Error('A tournament needs at least 2 players.');
  }

  const result = runKnockout(players.map((p) => p.id), 1, tournamentId);

  for (const match of result.matches) {
    insert(
      'INSERT INTO tournament_matches (tournament_id, round, player1_id, player2_id, winner_id, is_consolation) VALUES (?, ?, ?, ?, ?, ?)',
      [match.tournament_id, match.round, match.player1_id, match.player2_id, match.winner_id, match.is_consolation]
    );
  }

  run(
    'UPDATE tournaments SET status = ?, champion_id = ?, runner_up_id = ?, third_place_id = ? WHERE id = ?',
    ['completed', result.champion, result.runnerUp, result.third, tournamentId]
  );
  await saveDB();
  return result;
}

export async function resetTournament(tournamentId) {
  await initDB();
  run('DELETE FROM tournament_matches WHERE tournament_id = ?', [tournamentId]);
  run('UPDATE tournaments SET status = ?, champion_id = NULL, runner_up_id = NULL, third_place_id = NULL WHERE id = ?', ['pending', tournamentId]);
  await saveDB();
}

export function getRanking(tournamentId) {
  const rows = all(`
    SELECT
      t.id,
      t.status,
      t.champion_id,
      t.runner_up_id,
      t.third_place_id,
      c.name AS champion_name,
      r.name AS runner_up_name,
      th.name AS third_place_name
    FROM tournaments t
    LEFT JOIN players c ON c.id = t.champion_id
    LEFT JOIN players r ON r.id = t.runner_up_id
    LEFT JOIN players th ON th.id = t.third_place_id
    WHERE t.id = ?
  `, [tournamentId]);
  return rows[0] || null;
}
