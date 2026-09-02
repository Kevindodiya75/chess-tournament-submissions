<script>
  import { onMount, onDestroy } from 'svelte';
  import { db } from '../../db/database.js';
  import { playerStore } from '../../stores/playerStore.js';
  import { tournamentStore } from '../../stores/tournamentStore.js';
  import MatchCard from '../Match/MatchCard.svelte';
  import LeaderboardTable from '../Match/LeaderboardTable.svelte';
  import WinnersPodiumModal from '../Match/WinnersPodiumModal.svelte';
  import { calculateLeaderboard } from '../../lib/leaderboard.js';

  export let tournament;
  export let onBack;

  let activeTab = 'matches'; // 'matches', 'standings'
  let matches = [];
  let players = [];
  let playersMap = new Map();
  let standings = [];
  let activeRound = 1;
  let showPodiumModal = false;
  let errorMsg = '';

  $: if (tournament) {
    activeRound = tournament.currentRound || 1;
  }

  $: roundMatches = matches.filter(m => m.roundNumber === activeRound);
  $: allCurrentRoundCompleted = roundMatches.length > 0 && roundMatches.every(m => m.status === 'Completed');

  let subscription;

  onMount(async () => {
    await loadTournamentData();
    // Live subscriber for IndexedDB updates
    const interval = setInterval(loadTournamentData, 1000);
    return () => clearInterval(interval);
  });

  async function loadTournamentData() {
    // Load participating players
    const assignments = await db.tournament_players
      .where('tournamentId')
      .equals(tournament.id)
      .toArray();

    const pIds = assignments.map(a => a.playerId);
    players = await db.players.where('id').anyOf(pIds).toArray();
    playersMap = new Map(players.map(p => [p.id, p]));

    // Load matches
    matches = await db.matches
      .where('tournamentId')
      .equals(tournament.id)
      .toArray();

    // Compute leaderboard
    standings = calculateLeaderboard(players, matches);
  }

  async function handleSimulateRound() {
    try {
      errorMsg = '';
      await tournamentStore.simulateRound(tournament.id, activeRound);
      await loadTournamentData();
    } catch (err) {
      errorMsg = err.message;
    }
  }

  async function handleNextRound() {
    try {
      errorMsg = '';
      const res = await tournamentStore.nextRound(tournament.id);
      if (res.completed) {
        showPodiumModal = true;
      } else {
        activeRound = res.round;
      }
      await loadTournamentData();
    } catch (err) {
      errorMsg = err.message;
    }
  }

  function handleCompleteTournament() {
    showPodiumModal = true;
  }
</script>

<div class="detail-container">
  <!-- Top Navigation & Summary Banner -->
  <div class="banner-card">
    <div class="banner-top">
      <button class="btn-secondary btn-back" on:click={onBack}>← Back to Tournaments</button>
      <div class="badges">
        <span class="badge badge-{tournament.status.toLowerCase().replace(' ', '-')}">
          {tournament.status}
        </span>
        <span class="round-badge">
          Round {tournament.currentRound} of {tournament.totalRounds}
        </span>
      </div>
    </div>

    <div class="banner-header">
      <h2>🏆 {tournament.name}</h2>
      <p class="meta-date">Date: {tournament.date} | Total Participants: {players.length}</p>
    </div>

    <div class="tab-controls">
      <button 
        class="tab-btn {activeTab === 'matches' ? 'active' : ''}"
        on:click={() => activeTab = 'matches'}
      >
        ⚔️ Round Pairings & Matches
      </button>
      <button 
        class="tab-btn {activeTab === 'standings' ? 'active' : ''}"
        on:click={() => activeTab = 'standings'}
      >
        📊 Leaderboard & Standings
      </button>
    </div>
  </div>

  {#if errorMsg}
    <div class="error-banner">⚠️ {errorMsg}</div>
  {/if}

  {#if activeTab === 'matches'}
    <!-- Round Selection & Simulation Bar -->
    <div class="round-bar">
      <div class="round-selector">
        <span class="label">Select Round:</span>
        {#each Array(tournament.currentRound) as _, index}
          <button 
            class="round-btn {activeRound === index + 1 ? 'active' : ''}"
            on:click={() => activeRound = index + 1}
          >
            Round {index + 1}
          </button>
        {/each}
      </div>

      <div class="round-actions">
        {#if tournament.status === 'In Progress'}
          <button class="btn-secondary" on:click={handleSimulateRound}>
            🎲 Simulate All Round Matches
          </button>
          {#if activeRound === tournament.currentRound}
            {#if tournament.currentRound < tournament.totalRounds}
              <button class="btn-primary" on:click={handleNextRound}>
                Next Round →
              </button>
            {:else}
              <button class="btn-success" on:click={handleNextRound}>
                🏆 Complete & View Winners
              </button>
            {/if}
          {/if}
        {:else if tournament.status === 'Completed'}
          <button class="btn-primary" on:click={handleCompleteTournament}>
            🥇 View Winners Podium
          </button>
        {/if}
      </div>
    </div>

    <!-- Match Grid -->
    <div class="matches-grid">
      {#if roundMatches.length === 0}
        <div class="empty-state">No matches paired for this round.</div>
      {:else}
        {#each roundMatches as match (match.id)}
          <MatchCard {match} {playersMap} />
        {/each}
      {/if}
    </div>
  {:else}
    <!-- Leaderboard Standings View -->
    <LeaderboardTable {standings} />
  {/if}
</div>

<WinnersPodiumModal 
  isOpen={showPodiumModal}
  {standings}
  tournamentName={tournament.name}
  onClose={() => showPodiumModal = false}
/>

<style>
  .detail-container { display: flex; flex-direction: column; gap: 1.25rem; }
  .banner-card {
    background-color: var(--bg-card); border: 1px solid var(--border-color);
    border-radius: var(--radius-lg); padding: 1.25rem 1.5rem;
    box-shadow: var(--shadow-lg); display: flex; flex-direction: column; gap: 1rem;
  }
  .banner-top { display: flex; justify-content: space-between; align-items: center; }
  .btn-back { font-size: 0.85rem; padding: 0.4rem 0.8rem; }
  .badges { display: flex; gap: 0.5rem; align-items: center; }
  .round-badge {
    background-color: var(--bg-surface-hover); color: var(--accent-gold);
    padding: 0.25rem 0.6rem; border-radius: 9999px; font-size: 0.75rem; font-weight: 700;
  }
  .banner-header h2 { font-size: 1.6rem; color: var(--accent-gold); }
  .meta-date { font-size: 0.85rem; color: var(--text-muted); }

  .tab-controls { display: flex; gap: 0.5rem; border-top: 1px solid var(--border-color); padding-top: 1rem; }
  .tab-btn {
    background: transparent; color: var(--text-muted); padding: 0.6rem 1.2rem;
    border-radius: var(--radius-sm); font-size: 0.9rem;
  }
  .tab-btn:hover { background-color: var(--bg-surface); color: var(--text-main); }
  .tab-btn.active { background-color: var(--bg-surface-hover); color: var(--accent-gold); border: 1px solid var(--border-color); }

  .round-bar {
    display: flex; justify-content: space-between; align-items: center;
    background-color: var(--bg-surface); padding: 0.75rem 1rem; border-radius: var(--radius-md);
    border: 1px solid var(--border-color); flex-wrap: wrap; gap: 1rem;
  }
  .round-selector { display: flex; align-items: center; gap: 0.5rem; }
  .round-selector .label { font-size: 0.85rem; color: var(--text-muted); }
  .round-btn {
    background-color: var(--bg-card); color: var(--text-muted); padding: 0.35rem 0.75rem;
    border-radius: var(--radius-sm); font-size: 0.8rem; border: 1px solid var(--border-color);
  }
  .round-btn.active { background-color: var(--accent-gold); color: #0f172a; font-weight: 700; }
  .round-actions { display: flex; gap: 0.5rem; }

  .matches-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(360px, 1fr)); gap: 1.5rem; }
  .empty-state { text-align: center; padding: 2rem; color: var(--text-muted); grid-column: 1 / -1; }
  .error-banner { background-color: rgba(244, 63, 94, 0.15); border: 1px solid var(--accent-rose); color: var(--accent-rose); padding: 0.6rem 1rem; border-radius: var(--radius-md); }
</style>
