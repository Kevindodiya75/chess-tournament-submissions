const API_URL = "http://localhost:5000/tournaments";

export async function getTournaments() {
  const response = await fetch(API_URL);
  return await response.json();
}

export async function addTournament(tournament) {
  const response = await fetch(API_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify(tournament),
  });

  return await response.json();
}

export async function updateTournament(id, tournament) {
  const response = await fetch(`${API_URL}/${id}`, {
    method: "PUT",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify(tournament),
  });

  return await response.json();
}

export async function deleteTournament(id) {
  const response = await fetch(`${API_URL}/${id}`, {
    method: "DELETE",
  });

  return await response.json();
}