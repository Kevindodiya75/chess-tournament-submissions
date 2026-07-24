<script>
  import PlayerForm from '../components/players/PlayerForm.svelte';
  import PlayerList from '../components/players/PlayerList.svelte';
  import {
    players,
    addPlayer,
    updatePlayer,
    deletePlayer
  } from '../stores/playerStore.js';

  let selectedPlayer = null;

  function handleSave(event) {
    const playerData = event.detail;

    if (selectedPlayer) {
      updatePlayer(playerData);
    } else {
      addPlayer(playerData);
    }

    selectedPlayer = null;
  }

  function handleEdit(event) {
    selectedPlayer = event.detail;
  }

  function handleDelete(event) {
    const playerId = event.detail;

    if (confirm('Are you sure you want to delete this player?')) {
      deletePlayer(playerId);

      if (selectedPlayer?.id === playerId) {
        selectedPlayer = null;
      }
    }
  }
</script>

<section class="players-page">
  <h1>Player Management</h1>

  <PlayerForm player={selectedPlayer} on:save={handleSave} />

  <div class="list-section">
    <PlayerList
      players={$players}
      on:edit={handleEdit}
      on:delete={handleDelete}
    />
  </div>
</section>

<style>
  .players-page {
    max-width: 900px;
    margin: 0 auto;
    padding: 24px;
  }

  h1 {
    margin-bottom: 24px;
  }

  .list-section {
    margin-top: 24px;
  }
</style>
