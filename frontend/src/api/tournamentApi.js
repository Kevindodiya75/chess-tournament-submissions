const BASE_URL = `${import.meta.env.VITE_API_URL}`;

export async function getTournaments() {
  const response = await fetch(`${BASE_URL}/tournaments`);
  return await response.json();
}

export async function addTournament(tournament) {
  const response = await fetch(`${BASE_URL}/tournaments`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json"
    },
    body: JSON.stringify(tournament)
  });

  return await response.json();
}

export async function deleteTournament(id) {
  const response = await fetch(`${BASE_URL}/tournaments/${id}`, {
    method: "DELETE"
  });

  return await response.json();
}