const API_URL = "http://localhost:5000/players";

export async function getPlayers() {
  const response = await fetch(API_URL);
  return response.json();
}

export async function addPlayer(player) {
  const response = await fetch(API_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify(player),
  });

  return response.json();
}

export async function deletePlayer(id) {
  const response = await fetch(`${API_URL}/${id}`, {
    method: "DELETE",
  });

  return response.json();
}

export async function updatePlayer(id, player) {
  const response = await fetch(`${API_URL}/${id}`, {
    method: "PUT",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify(player),
  });

  return response.json();
}