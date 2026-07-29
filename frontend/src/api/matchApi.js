const BASE_URL = `${import.meta.env.VITE_API_URL}`;

export async function generateMatches(tournamentId) {
  const response = await fetch(
    `${BASE_URL}/tournaments/${tournamentId}/generate-matches`,
    {
      method: "POST"
    }
  );

  return await response.json();
}

export async function getMatches() {
  const response = await fetch(`${BASE_URL}/matches`);
  return await response.json();
}

export async function playTournament(tournamentId) {
  const response = await fetch(
    `${BASE_URL}/tournaments/${tournamentId}/play`,
    {
      method: "POST"
    }
  );

  return await response.json();
}