<script>
  import { createEventDispatcher } from 'svelte';

  export let player = null;

  const dispatch = createEventDispatcher();

  let playerName = '';
  let playerAge = '';
  let playerRating = '';

  $: if (player) {
    playerName = player.name ?? '';
    playerAge = player.age ?? '';
    playerRating = player.rating ?? '';
  }

  function savePlayer() {
    if (playerName.trim() === '' || playerAge === '') {
      alert('Please enter the player name and age.');
      return;
    }

    const playerData = {
      name: playerName.trim(),
      age: Number(playerAge),
      rating: playerRating === '' ? null : Number(playerRating)
    };

    if (player?.id) {
      playerData.id = player.id;
    }

    dispatch('save', playerData);
    clearForm();
  }

  function clearForm() {
    playerName = '';
    playerAge = '';
    playerRating = '';
  }
</script>

<form on:submit|preventDefault={savePlayer}>
  <div class="form-group">
    <label for="player-name">Player Name</label>
    <input id="player-name" type="text" bind:value={playerName} required />
  </div>

  <div class="form-group">
    <label for="player-age">Player Age</label>
    <input id="player-age" type="number" min="1" bind:value={playerAge} required />
  </div>

  <div class="form-group">
    <label for="player-rating">Player Rating (optional)</label>
    <input id="player-rating" type="number" min="0" bind:value={playerRating} />
  </div>

  <div class="form-actions">
    <button type="submit">Save Player</button>
    <button type="button" on:click={clearForm}>Clear</button>
  </div>
</form>

<style>
  form {
    max-width: 420px;
    padding: 20px;
    border: 1px solid #d1d5db;
    border-radius: 8px;
    background: white;
  }

  .form-group {
    display: flex;
    flex-direction: column;
    gap: 6px;
    margin-bottom: 16px;
  }

  input {
    padding: 9px;
    border: 1px solid #9ca3af;
    border-radius: 4px;
  }

  .form-actions {
    display: flex;
    gap: 10px;
  }

  button {
    padding: 9px 14px;
    border: 0;
    border-radius: 4px;
    cursor: pointer;
  }

  button[type='submit'] {
    color: white;
    background: #2563eb;
  }

  button[type='button'] {
    background: #e5e7eb;
  }
</style>
