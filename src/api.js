// Svelte API Client wrapper for backend integration

// Helper to make fetch requests and handle JSON errors
async function fetchAPI(url, options = {}) {
  const defaultHeaders = {
    'Content-Type': 'application/json'
  };

  const response = await fetch(url, {
    ...options,
    headers: {
      ...defaultHeaders,
      ...options.headers
    }
  });

  const data = await response.json();

  if (!response.ok) {
    throw new Error(data.error || 'API request failed.');
  }

  return data;
}

// ---- 👥 Players API Client ----

export async function getPlayers() {
  return fetchAPI('/api/players');
}

export async function addPlayer(name, rating) {
  return fetchAPI('/api/players', {
    method: 'POST',
    body: JSON.stringify({ name, rating })
  });
}

export async function updatePlayer(id, name, rating) {
  return fetchAPI(`/api/players/${id}`, {
    method: 'PUT',
    body: JSON.stringify({ name, rating })
  });
}

export async function deletePlayer(id) {
  return fetchAPI(`/api/players/${id}`, {
    method: 'DELETE'
  });
}

// ---- ⚔️ Tournaments API Client ----

export async function getTournaments() {
  return fetchAPI('/api/tournaments');
}

export async function createTournament(name, date, totalRounds) {
  return fetchAPI('/api/tournaments', {
    method: 'POST',
    body: JSON.stringify({ name, date, totalRounds })
  });
}

export async function updateTournament(id, name, date) {
  return fetchAPI(`/api/tournaments/${id}`, {
    method: 'PUT',
    body: JSON.stringify({ name, date })
  });
}

export async function deleteTournament(id) {
  return fetchAPI(`/api/tournaments/${id}`, {
    method: 'DELETE'
  });
}

export async function getTournamentDetails(id) {
  return fetchAPI(`/api/tournaments/${id}`);
}

export async function saveTournamentRoster(id, playerIds) {
  return fetchAPI(`/api/tournaments/${id}/players`, {
    method: 'POST',
    body: JSON.stringify({ playerIds })
  });
}

export async function startTournament(id) {
  return fetchAPI(`/api/tournaments/${id}/start`, {
    method: 'POST'
  });
}

export async function generatePairings(id) {
  return fetchAPI(`/api/tournaments/${id}/pairings`, {
    method: 'POST'
  });
}

export async function recordMatchResult(matchId, result) {
  return fetchAPI(`/api/matches/${matchId}`, {
    method: 'PUT',
    body: JSON.stringify({ result })
  });
}

export async function simulateRoundMatches(id) {
  return fetchAPI(`/api/tournaments/${id}/simulate-round`, {
    method: 'POST'
  });
}

export async function advanceTournamentRound(id) {
  return fetchAPI(`/api/tournaments/${id}/advance`, {
    method: 'POST'
  });
}
