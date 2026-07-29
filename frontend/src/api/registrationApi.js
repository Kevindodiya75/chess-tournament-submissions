const BASE_URL = "http://localhost:3000";

export async function getTournamentPlayers(id) {
  const response = await fetch(`${BASE_URL}/tournaments/${id}/players`);
  return await response.json();
}

export async function registerPlayer(tournamentId, playerId) {
  const response = await fetch(
    `${BASE_URL}/tournaments/${tournamentId}/players`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        player_id: playerId
      })
    }
  );

  return await response.json();
}

export async function unregisterPlayer(tournamentId, playerId) {
  const response = await fetch(
    `${BASE_URL}/tournaments/${tournamentId}/players/${playerId}`,
    {
      method: "DELETE"
    }
  );

  return await response.json();
}