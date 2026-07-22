<script>
  import { onMount } from "svelte";
  import { getPlayers, addPlayer, deletePlayer } from "../services/playerService";

  let players = [];

  let newPlayer = {
    name: "",
    email: "",
    rating: ""
  };

  async function loadPlayers() {
    players = await getPlayers();
  }

  async function savePlayer() {
    if (!newPlayer.name.trim()) {
      alert("Player name is required");
      return;
    }

    await addPlayer(newPlayer);

    newPlayer = {
      name: "",
      email: "",
      rating: ""
    };

    loadPlayers();
  }

  async function removePlayer(id) {
    await deletePlayer(id);
    loadPlayers();
  }

  onMount(loadPlayers);
</script>

<h1>Chess Tournament - Players</h1>

<div class="form">
  <input
    bind:value={newPlayer.name}
    placeholder="Player Name"
  />

  <input
    bind:value={newPlayer.email}
    placeholder="Email"
  />

  <input
    bind:value={newPlayer.rating}
    type="number"
    placeholder="Rating"
  />

  <button on:click={savePlayer}>
    Add Player
  </button>
</div>

<hr>

<table>
  <thead>
    <tr>
      <th>ID</th>
      <th>Name</th>
      <th>Email</th>
      <th>Rating</th>
      <th>Action</th>
    </tr>
  </thead>

  <tbody>
    {#each players as player}
      <tr>
        <td>{player.id}</td>
        <td>{player.name}</td>
        <td>{player.email}</td>
        <td>{player.rating}</td>
        <td>
          <button on:click={() => removePlayer(player.id)}>
            Delete
          </button>
        </td>
      </tr>
    {/each}
  </tbody>
</table>

<style>
  .form {
    display: flex;
    gap: 10px;
    margin-bottom: 20px;
    flex-wrap: wrap;
  }

  input {
    padding: 8px;
  }

  button {
    padding: 8px 16px;
    cursor: pointer;
  }

  table {
    width: 100%;
    border-collapse: collapse;
  }

  th,
  td {
    border: 1px solid #ccc;
    padding: 10px;
    text-align: left;
  }
</style>