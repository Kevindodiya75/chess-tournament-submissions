const BASE_URL = "http://localhost:3000";

export async function getRankings(tournamentId) {
  const response = await fetch(
    `${BASE_URL}/tournaments/${tournamentId}/rankings`
  );

  return await response.json();
}