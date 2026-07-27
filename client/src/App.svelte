<script>
  import { onMount } from 'svelte';

  let players = [];
  let newName = '';
  let newRating = 1200;

  let editingPlayer = null;
  let editName = '';
  let editRating = 1200;

  let tournaments = [];
  let newTournamentName = '';
  let newTournamentDate = '';

  let selectedTournament = null;
  let tournamentMatches = [];
  let rankings = [];

  async function loadPlayers() {
    const res = await fetch('http://localhost:3001/players');
    players = await res.json();
  }

  async function addPlayer() {
    await fetch('http://localhost:3001/players', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name: newName, rating: newRating })
    });

    newName = '';
    newRating = 1200;
    loadPlayers();
  }

  async function deletePlayer(id) {
    await fetch(`http://localhost:3001/players/${id}`, {
      method: 'DELETE'
    });
    loadPlayers();
  }

  function startEdit(player) {
    editingPlayer = player;
    editName = player.name;
    editRating = player.rating;
  }

  async function saveEdit() {
    await fetch(`http://localhost:3001/players/${editingPlayer.id}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name: editName, rating: editRating })
    });

    editingPlayer = null;
    loadPlayers();
  }

  function cancelEdit() {
    editingPlayer = null;
  }

  async function loadTournaments() {
    const res = await fetch('http://localhost:3001/tournaments');
    tournaments = await res.json();
  }

  async function addTournament() {
    await fetch('http://localhost:3001/tournaments', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name: newTournamentName, date: newTournamentDate })
    });

    newTournamentName = '';
    newTournamentDate = '';
    loadTournaments();
  }

  async function openTournament(tournament) {
    selectedTournament = tournament;
    await loadTournamentMatches();
    await loadRankings();
  }

  async function loadTournamentMatches() {
    const res = await fetch(`http://localhost:3001/tournaments/${selectedTournament.id}/matches`);
    tournamentMatches = await res.json();
  }

  async function loadRankings() {
    const res = await fetch(`http://localhost:3001/tournaments/${selectedTournament.id}/rankings`);
    rankings = await res.json();
  }

  async function addPlayerToTournament(playerId) {
    await fetch(`http://localhost:3001/tournaments/${selectedTournament.id}/players`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ playerId })
    });
  }

  async function generateMatches() {
    await fetch(`http://localhost:3001/tournaments/${selectedTournament.id}/generate-matches`, {
      method: 'POST'
    });
    loadTournamentMatches();
    loadRankings();
  }

  function closeTournament() {
    selectedTournament = null;
  }

  onMount(() => {
    loadPlayers();
    loadTournaments();
  });
</script>

<h1>Chess Tournament Manager</h1>

<h2>Players</h2>

<ul>
  {#each players as player}
    <li>
      {player.name} - Rating: {player.rating}
      <button on:click={() => startEdit(player)}>Edit</button>
      <button on:click={() => deletePlayer(player.id)}>Delete</button>
    </li>
  {/each}
</ul>

{#if editingPlayer}
  <h3>Edit Player</h3>
  <input type="text" bind:value={editName} />
  <input type="number" bind:value={editRating} />
  <button on:click={saveEdit}>Save</button>
  <button on:click={cancelEdit}>Cancel</button>
{/if}

<h3>Add Player</h3>

<input type="text" placeholder="Name" bind:value={newName} />
<input type="number" placeholder="Rating" bind:value={newRating} />
<button on:click={addPlayer}>Add Player</button>

<h2>Tournaments</h2>

<ul>
  {#each tournaments as tournament}
    <li>
      {tournament.name} - {tournament.date} - Status: {tournament.status}
      <button on:click={() => openTournament(tournament)}>View</button>
    </li>
  {/each}
</ul>

<h3>Create Tournament</h3>

<input type="text" placeholder="Tournament Name" bind:value={newTournamentName} />
<input type="date" bind:value={newTournamentDate} />
<button on:click={addTournament}>Create Tournament</button>

{#if selectedTournament}
  <hr />
  <h2>{selectedTournament.name}</h2>
  <button on:click={closeTournament}>Close</button>

  <h3>Add Existing Player to This Tournament</h3>
  {#each players as player}
    <button on:click={() => addPlayerToTournament(player.id)}>{player.name}</button>
  {/each}

  <h3>Matches</h3>
  <button on:click={generateMatches}>Generate Matches</button>
  <ul>
    {#each tournamentMatches as match}
      <li>Match #{match.id}: Player {match.player1_id} vs Player {match.player2_id} — Winner: Player {match.winner_id}</li>
    {/each}
  </ul>

  <h3>Rankings</h3>
  <ol>
    {#each rankings as rank}
      <li>{rank.name} — {rank.wins} wins</li>
    {/each}
  </ol>
{/if}