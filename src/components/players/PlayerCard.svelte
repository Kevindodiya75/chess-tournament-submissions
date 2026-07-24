<script>
  import { createEventDispatcher } from 'svelte';

  export let player;

  const dispatch = createEventDispatcher();

  function editPlayer() {
    dispatch('edit', player);
  }

  function deletePlayer() {
    dispatch('delete', player.id);
  }
</script>

<article class="player-card">
  <h3>{player.name}</h3>

  <p><strong>Age:</strong> {player.age}</p>
  <p>
    <strong>Rating:</strong>
    {player.rating === null || player.rating === '' ? 'Not Rated' : player.rating}
  </p>

  <div class="card-actions">
    <button type="button" class="edit-button" on:click={editPlayer}>Edit</button>
    <button type="button" class="delete-button" on:click={deletePlayer}>Delete</button>
  </div>
</article>

<style>
  .player-card {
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
