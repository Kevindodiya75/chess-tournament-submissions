const BASE_URL = `${import.meta.env.VITE_API_URL}`;

export async function getRankings(tournamentId) {
  const response = await fetch(
    `${BASE_URL}/tournaments/${tournamentId}/rankings`
  );

  return await response.json();
}