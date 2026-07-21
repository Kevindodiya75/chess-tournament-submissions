// Simple localStorage-backed "database" layer for the Chess Tournament Management System.
// Keeps the app dependency-free (no server) while still giving CRUD + persistence.

const KEYS = {
  players: 'ctms_players',
  tournaments: 'ctms_tournaments'
};

function load(key) {
  try {
    const raw = localStorage.getItem(key);
    return raw ? JSON.parse(raw) : [];
  } catch (e) {
    console.error('Failed to load', key, e);
    return [];
  }
}

function save(key, value) {
  try {
    localStorage.setItem(key, JSON.stringify(value));
  } catch (e) {
    console.error('Failed to save', key, e);
  }
}

function uid() {
  return Date.now().toString(36) + Math.random().toString(36).slice(2, 8);
}

// ---------- Players ----------
export const PlayersDB = {
  getAll() {
    return load(KEYS.players);
  },
  create({ name, rating }) {
    const players = load(KEYS.players);
    const player = {
      id: uid(),
      name: name.trim(),
      rating: rating ? Number(rating) : null,
      createdAt: new Date().toISOString()
    };
    players.push(player);
    save(KEYS.players, players);
    return player;
  },
  update(id, updates) {
    const players = load(KEYS.players);
    const idx = players.findIndex(p => p.id === id);
    if (idx === -1) return null;
    players[idx] = { ...players[idx], ...updates };
    save(KEYS.players, players);
    return players[idx];
  },
  delete(id) {
    const players = load(KEYS.players).filter(p => p.id !== id);
    save(KEYS.players, players);
  }
};

// ---------- Tournaments ----------
export const TournamentsDB = {
  getAll() {
    return load(KEYS.tournaments);
  },
  getById(id) {
    return load(KEYS.tournaments).find(t => t.id === id) || null;
  },
  create({ name, date }) {
    const tournaments = load(KEYS.tournaments);
    const tournament = {
      id: uid(),
      name: name.trim(),
      date: date || new Date().toISOString().slice(0, 10),
      status: 'pending', // pending -> ongoing -> completed
      playerIds: [],
      rounds: [],       // array of rounds, each round = array of matches
      thirdPlaceMatch: null,
      rankings: null,   // { first, second, third } player ids, set when completed
      createdAt: new Date().toISOString()
    };
    tournaments.push(tournament);
    save(KEYS.tournaments, tournaments);
    return tournament;
  },
  update(id, updates) {
    const tournaments = load(KEYS.tournaments);
    const idx = tournaments.findIndex(t => t.id === id);
    if (idx === -1) return null;
    tournaments[idx] = { ...tournaments[idx], ...updates };
    save(KEYS.tournaments, tournaments);
    return tournaments[idx];
  },
  delete(id) {
    const tournaments = load(KEYS.tournaments).filter(t => t.id !== id);
    save(KEYS.tournaments, tournaments);
  }
};
