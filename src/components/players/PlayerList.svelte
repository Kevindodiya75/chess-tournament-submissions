<script>
  import { createEventDispatcher } from 'svelte';
  import PlayerCard from './PlayerCard.svelte';

  export let players = [];

  const dispatch = createEventDispatcher();

  function handleEdit(event) {
    dispatch('edit', event.detail);
  }

  function handleDelete(event) {
    dispatch('delete', event.detail);
  }
</script>

{#if players.length === 0}
  <p class="empty-message">No players found.</p>
{:else}
  <div class="player-list">
    {#each players as player (player.id)}
      <PlayerCard
        {player}
        on:edit={handleEdit}
        on:delete={handleDelete}
      />
    {/each}
  </div>
{/if}

<style>
  .player-list {
    display: grid;
    gap: 16px;
  }

  .empty-message {
    padding: 16px;
    color: #6b7280;
    text-align: center;
  }
</style>
