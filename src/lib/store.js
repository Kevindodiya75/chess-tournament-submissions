// Data store using localStorage for persistence
// Utility: generate unique IDs
function generateId() {
  return Date.now().toString(36) + Math.random().toString(36).substr(2, 9);
}

// ============================================
// Storage helpers
// ============================================

function loadFromStorage(key, defaultValue) {
  if (typeof window === 'undefined') return defaultValue;
  try {
    const data = localStorage.getItem(key);
    return data ? JSON.parse(data) : defaultValue;
  } catch {
    return defaultValue;
  }
}

function saveToStorage(key, data) {
  if (typeof window === 'undefined') return;
  localStorage.setItem(key, JSON.stringify(data));
}

// ============================================
// Svelte stores using runes-compatible approach
// We export functions that manipulate data and 
// use $state in components
// ============================================

// Player operations
export function getPlayers() {
  return loadFromStorage('chess_players', []);
}

export function savePlayer(player) {
  const players = getPlayers();
  const existing = players.findIndex(p => p.id === player.id);
  if (existing >= 0) {
    players[existing] = { ...players[existing], ...player };
  } else {
    player.id = generateId();
    player.createdAt = new Date().toISOString();
    players.push(player);
  }
  saveToStorage('chess_players', players);
  return players;
}

export function deletePlayer(id) {
  let players = getPlayers();
  players = players.filter(p => p.id !== id);
  saveToStorage('chess_players', players);

  // Also remove player from any tournaments
  let tournaments = getTournaments();
  tournaments = tournaments.map(t => ({
    ...t,
    playerIds: (t.playerIds || []).filter(pid => pid !== id)
  }));
  saveToStorage('chess_tournaments', tournaments);

  return players;
}

// Tournament operations
export function getTournaments() {
  return loadFromStorage('chess_tournaments', []);
}

export function saveTournament(tournament) {
  const tournaments = getTournaments();
  const existing = tournaments.findIndex(t => t.id === tournament.id);
  if (existing >= 0) {
    tournaments[existing] = { ...tournaments[existing], ...tournament };
  } else {
    tournament.id = generateId();
    tournament.createdAt = new Date().toISOString();
    tournament.playerIds = tournament.playerIds || [];
    tournament.matches = tournament.matches || [];
    tournament.status = tournament.status || 'pending';
    tournaments.push(tournament);
  }
  saveToStorage('chess_tournaments', tournaments);
  return tournaments;
}

export function deleteTournament(id) {
  let tournaments = getTournaments();
  tournaments = tournaments.filter(t => t.id !== id);
  saveToStorage('chess_tournaments', tournaments);
  return tournaments;
}

export function addPlayerToTournament(tournamentId, playerId) {
  const tournaments = getTournaments();
  const tournament = tournaments.find(t => t.id === tournamentId);
  if (tournament && !tournament.playerIds.includes(playerId)) {
    tournament.playerIds.push(playerId);
    saveToStorage('chess_tournaments', tournaments);
  }
  return tournaments;
}

export function removePlayerFromTournament(tournamentId, playerId) {
  const tournaments = getTournaments();
  const tournament = tournaments.find(t => t.id === tournamentId);
  if (tournament) {
    tournament.playerIds = tournament.playerIds.filter(id => id !== playerId);
    saveToStorage('chess_tournaments', tournaments);
  }
  return tournaments;
}

// ============================================
// Match System
// ============================================

// Shuffle array (Fisher-Yates)
function shuffle(array) {
  const arr = [...array];
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
}

export function generateMatches(tournamentId) {
  const tournaments = getTournaments();
  const tournament = tournaments.find(t => t.id === tournamentId);
  if (!tournament) return tournaments;

  const players = getPlayers();
  const tournamentPlayers = tournament.playerIds
    .map(id => players.find(p => p.id === id))
    .filter(Boolean);

  if (tournamentPlayers.length < 2) return tournaments;

  // Shuffle players for random pairing
  const shuffled = shuffle(tournamentPlayers);
  const matches = [];

  // Create round-robin style matches for small groups,
  // or single elimination for larger groups
  if (shuffled.length <= 8) {
    // Round-robin: every player plays every other player
    let matchNum = 1;
    for (let i = 0; i < shuffled.length; i++) {
      for (let j = i + 1; j < shuffled.length; j++) {
        matches.push({
          id: generateId(),
          matchNumber: matchNum++,
          player1Id: shuffled[i].id,
          player2Id: shuffled[j].id,
          winnerId: null,
          status: 'pending'
        });
      }
    }
  } else {
    // Random pairing for larger groups
    let matchNum = 1;
    for (let i = 0; i < shuffled.length - 1; i += 2) {
      matches.push({
        id: generateId(),
        matchNumber: matchNum++,
        player1Id: shuffled[i].id,
        player2Id: shuffled[i + 1].id,
        winnerId: null,
        status: 'pending'
      });
    }
  }

  tournament.matches = matches;
  tournament.status = 'active';
  saveToStorage('chess_tournaments', tournaments);
  return tournaments;
}

export function simulateMatches(tournamentId) {
  const tournaments = getTournaments();
  const tournament = tournaments.find(t => t.id === tournamentId);
  if (!tournament) return tournaments;

  tournament.matches = tournament.matches.map(match => {
    if (match.status === 'pending') {
      // Randomly select a winner
      const winnerId = Math.random() < 0.5 ? match.player1Id : match.player2Id;
      return {
        ...match,
        winnerId,
        status: 'completed'
      };
    }
    return match;
  });

  tournament.status = 'completed';
  saveToStorage('chess_tournaments', tournaments);
  return tournaments;
}

// ============================================
// Rankings
// ============================================

export function getRankings(tournamentId) {
  const tournaments = getTournaments();
  const tournament = tournaments.find(t => t.id === tournamentId);
  if (!tournament) return [];

  const players = getPlayers();
  const scores = {};

  // Initialize scores for all tournament players
  tournament.playerIds.forEach(id => {
    scores[id] = { wins: 0, losses: 0, points: 0 };
  });

  // Count wins/losses from completed matches
  tournament.matches.forEach(match => {
    if (match.status === 'completed' && match.winnerId) {
      const loserId = match.winnerId === match.player1Id ? match.player2Id : match.player1Id;
      if (scores[match.winnerId]) {
        scores[match.winnerId].wins += 1;
        scores[match.winnerId].points += 3;
      }
      if (scores[loserId]) {
        scores[loserId].losses += 1;
      }
    }
  });

  // Build rankings sorted by points (then wins)
  const rankings = Object.entries(scores)
    .map(([playerId, stats]) => {
      const player = players.find(p => p.id === playerId);
      return {
        playerId,
        playerName: player ? player.name : 'Unknown',
        playerRating: player ? player.rating : 0,
        ...stats
      };
    })
    .sort((a, b) => {
      if (b.points !== a.points) return b.points - a.points;
      return b.wins - a.wins;
    })
    .map((entry, index) => ({ ...entry, rank: index + 1 }));

  return rankings;
}

// Color generator for player avatars (deterministic based on name)
export function getPlayerColor(name) {
  const colors = [
    '#7c3aed', '#06b6d4', '#f59e0b', '#10b981',
    '#ec4899', '#8b5cf6', '#14b8a6', '#f97316',
    '#6366f1', '#84cc16', '#e11d48', '#0ea5e9'
  ];
  let hash = 0;
  for (let i = 0; i < name.length; i++) {
    hash = name.charCodeAt(i) + ((hash << 5) - hash);
  }
  return colors[Math.abs(hash) % colors.length];
}

export function getInitials(name) {
  return name
    .split(' ')
    .map(w => w[0])
    .join('')
    .toUpperCase()
    .slice(0, 2);
}
