<script>
  import { createEventDispatcher } from 'svelte';
  import { players } from '../../stores/playerStore.js';

  export let tournament;

  const dispatch = createEventDispatcher();
  let selectedPlayerIds = [];

  $: if (tournament) {
    selectedPlayerIds = (tournament.players || []).map(function (player) {
      return String(player.id ?? player);
    });
  }

  function savePlayers() {
    const selectedPlayers = $players.filter(function (player) {
      return selectedPlayerIds.includes(String(player.id));
    });

    const updatedTournament = {
      ...tournament,
      players: selectedPlayers
    };

    dispatch('savePlayers', updatedTournament);
  }
</script>

<section class="player-selector">
  <h2>Register Players</h2>

  {#if $players.length === 0}
    <p class="empty-message">No players are available to register.</p>
  {:else}
    <div class="player-options">
      {#each $players as player (player.id)}
        <label class="player-option">
          <input type="checkbox" value={String(player.id)} bind:group={selectedPlayerIds} />
          <span>{player.name}</span>
        </label>
      {/each}
    </div>

    <button type="button" on:click={savePlayers}>Save Players</button>
  {/if}
</section>

<style>
  .player-selector {
    max-width: 420px;
    margin-top: 24px;
    padding: 20px;
    border: 1px solid #d1d5db;
    border-radius: 8px;
    background: white;
  }

  h2 {
    margin: 0 0 16px;
    font-size: 1.2rem;
  }

  .player-options {
    display: grid;
    gap: 10px;
    margin-bottom: 16px;
  }

  .player-option {
    display: flex;
    align-items: center;
    gap: 8px;
  }

  button {
    padding: 9px 14px;
    border: 0;
    border-radius: 4px;
    color: white;
    background: #2563eb;
    cursor: pointer;
  }

  .empty-message {
    color: #6b7280;
  }
</style>
