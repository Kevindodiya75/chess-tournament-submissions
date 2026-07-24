<script>
  import { createEventDispatcher } from 'svelte';

  export let tournament;

  const dispatch = createEventDispatcher();

  let playerCount = 0;
  $: playerCount = tournament.players ? tournament.players.length : 0;

  function editTournament() {
    dispatch('edit', tournament);
  }

  function deleteTournament() {
    dispatch('delete', tournament.id);
  }
</script>

<article class="tournament-card">
  <h3>{tournament.name}</h3>

  <p><strong>Date:</strong> {tournament.date}</p>
  <p><strong>Location:</strong> {tournament.location}</p>
  <p><strong>Registered Players:</strong> {playerCount} Players</p>

  <div class="card-actions">
    <button type="button" class="edit-button" on:click={editTournament}>Edit</button>
    <button type="button" class="delete-button" on:click={deleteTournament}>Delete</button>
  </div>
</article>

<style>
  .tournament-card {
    padding: 16px;
    border: 1px solid #d1d5db;
    border-radius: 8px;
    background: white;
  }

  h3 {
    margin: 0 0 12px;
  }

  p {
    margin: 8px 0;
  }

  .card-actions {
    display: flex;
    gap: 10px;
    margin-top: 16px;
  }

  button {
    padding: 8px 12px;
    border: 0;
    border-radius: 4px;
    cursor: pointer;
  }

  .edit-button {
    color: white;
    background: #2563eb;
  }

  .delete-button {
    color: white;
    background: #dc2626;
  }
</style>
