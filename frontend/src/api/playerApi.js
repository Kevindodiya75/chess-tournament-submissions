const BASE_URL = "http://localhost:3000";

export async function getPlayers() {
  const response = await fetch(`${BASE_URL}/players`);
  return await response.json();
}

export async function addPlayer(player) {
  const response = await fetch(`${BASE_URL}/players`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json"
    },
    body: JSON.stringify(player)
  });

  return await response.json();
}

export async function deletePlayer(id) {
  const response = await fetch(`${BASE_URL}/players/${id}`, {
    method: "DELETE"
  });

  return await response.json();
}