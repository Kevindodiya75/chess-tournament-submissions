<script>
  import { createEventDispatcher } from 'svelte';
  import TournamentCard from './TournamentCard.svelte';

  export let tournaments = [];

  const dispatch = createEventDispatcher();

  function handleEdit(event) {
    dispatch('edit', event.detail);
  }

  function handleDelete(event) {
    dispatch('delete', event.detail);
  }
</script>

{#if tournaments.length === 0}
  <p class="empty-message">No tournaments available.</p>
{:else}
  <div class="tournament-list">
    {#each tournaments as tournament (tournament.id)}
      <TournamentCard
        {tournament}
        on:edit={handleEdit}
        on:delete={handleDelete}
      />
    {/each}
  </div>
{/if}

<style>
  .tournament-list {
    display: grid;
    gap: 16px;
  }

  .empty-message {
    padding: 16px;
    color: #6b7280;
    text-align: center;
  }
</style>
