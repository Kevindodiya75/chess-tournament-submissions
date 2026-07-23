<script>
  import { tournamentStore } from '../stores/tournamentStore.js';
  import RankingTable from '../components/Ranking/RankingTable.svelte';
  import Icon from '../components/UI/Icon.svelte';

  // State
  let selectedTournamentId = $state('');

  let tournaments = $derived($tournamentStore);
</script>

<div class="rankings-page">
  <div class="flex-row-between">
    <div class="page-header">
      <h1 class="page-title">Tournament Standings</h1>
      <p class="page-subtitle">Track scores, win records, and ELO ratings across tournaments or globally.</p>
    </div>

    <!-- Tournament Standings Filter -->
    <div class="filter-wrapper">
      <select 
        bind:value={selectedTournamentId} 
        class="form-select rankings-filter-select"
      >
        <option value="">🏆 Global Leaderboard</option>
        {#each tournaments as t}
          <option value={t.id}>⚔️ {t.name}</option>
        {/each}
      </select>
    </div>
  </div>

  <div class="rankings-content" style="margin-top: 1.5rem;">
    <RankingTable tournamentId={selectedTournamentId} />
  </div>
</div>

<style>
  .rankings-page {
    width: 100%;
    display: flex;
    flex-direction: column;
  }

  .rankings-filter-select {
    min-width: 240px;
    padding: 0.5rem 0.75rem;
    font-size: 0.9375rem;
    font-weight: 500;
  }

  @media (max-width: 640px) {
    .rankings-filter-select {
      width: 100%;
    }
  }
</style>
