<script>
  import RankingCard from './RankingCard.svelte';

  export let rankings = [];
</script>

{#if rankings.length === 0}
  <p class="empty-message">No rankings available.</p>
{:else}
  <div class="ranking-list">
    {#each rankings as ranking, index (ranking.playerName)}
      <RankingCard {ranking} position={index + 1} />
    {/each}
  </div>
{/if}

<style>
  .ranking-list {
    display: grid;
    gap: 16px;
  }

  .empty-message {
    padding: 16px;
    color: #6b7280;
    text-align: center;
  }
</style>
