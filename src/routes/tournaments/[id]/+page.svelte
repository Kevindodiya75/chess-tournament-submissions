<script>
  import { page } from '$app/state';
  import { goto } from '$app/navigation';
  import { onMount } from 'svelte';
  import {
    getTournaments, getPlayers, saveTournament,
    addPlayerToTournament, removePlayerFromTournament,
    generateMatches, simulateMatches, getRankings,
    getPlayerColor, getInitials
  } from '$lib/store.js';

  let tournament = $state(null);
  let allPlayers = $state([]);
  let toasts = $state([]);
  let showAddPlayersModal = $state(false);
  let selectedPlayerIds = $state([]);

  // Derived
  let tournamentPlayers = $derived(
    tournament
      ? (tournament.playerIds || [])
          .map(id => allPlayers.find(p => p.id === id))
          .filter(Boolean)
      : []
  );

  let availablePlayers = $derived(
    allPlayers.filter(p => !tournament?.playerIds?.includes(p.id))
  );

  let rankings = $derived(
    tournament ? getRankings(tournament.id) : []
  );

  let completedMatches = $derived(
    tournament ? (tournament.matches || []).filter(m => m.status === 'completed').length : 0
  );

  let totalMatches = $derived(
    tournament ? (tournament.matches || []).length : 0
  );

  function loadData() {
    const tournaments = getTournaments();
    const id = page.params.id;
    tournament = tournaments.find(t => t.id === id) || null;
    allPlayers = getPlayers();
  }

  onMount(() => {
    loadData();
    if (!tournament) {
      goto('/tournaments');
    }
  });

  function getPlayerName(id) {
    const p = allPlayers.find(pl => pl.id === id);
    return p ? p.name : 'Unknown';
  }

  // Add players modal
  function openAddPlayers() {
    selectedPlayerIds = [];
    showAddPlayersModal = true;
  }

  function togglePlayerSelection(playerId) {
    if (selectedPlayerIds.includes(playerId)) {
      selectedPlayerIds = selectedPlayerIds.filter(id => id !== playerId);
    } else {
      selectedPlayerIds = [...selectedPlayerIds, playerId];
    }
  }

  function confirmAddPlayers() {
    selectedPlayerIds.forEach(pid => {
      addPlayerToTournament(tournament.id, pid);
    });
    loadData();
    showAddPlayersModal = false;
    addToast(`${selectedPlayerIds.length} player(s) added!`, 'success');
  }

  function handleRemovePlayer(playerId) {
    const name = getPlayerName(playerId);
    if (confirm(`Remove ${name} from this tournament?`)) {
      removePlayerFromTournament(tournament.id, playerId);
      loadData();
      addToast(`${name} removed from tournament`, 'info');
    }
  }

  // Match system
  function handleGenerateMatches() {
    if (tournamentPlayers.length < 2) {
      addToast('Need at least 2 players to generate matches', 'error');
      return;
    }
    if (tournament.matches?.length > 0) {
      if (!confirm('This will replace existing matches. Continue?')) return;
    }
    generateMatches(tournament.id);
    loadData();
    addToast('Matches generated! Ready to simulate.', 'success');
  }

  function handleSimulateMatches() {
    simulateMatches(tournament.id);
    loadData();
    addToast('All matches simulated! Check the rankings below.', 'success');
  }

  function handleResetTournament() {
    if (!confirm('Reset all matches and results? Players will be kept.')) return;
    const tournaments = getTournaments();
    const t = tournaments.find(t2 => t2.id === tournament.id);
    if (t) {
      t.matches = [];
      t.status = 'pending';
      saveTournament(t);
      loadData();
      addToast('Tournament reset', 'info');
    }
  }

  function addToast(message, type = 'info') {
    const id = Date.now();
    toasts = [...toasts, { id, message, type }];
    setTimeout(() => {
      toasts = toasts.filter(t => t.id !== id);
    }, 3000);
  }
</script>

<svelte:head>
  <title>{tournament?.name || 'Tournament'} - ChessMaster</title>
  <meta name="description" content="Tournament details - View players, matches, and rankings" />
</svelte:head>

{#if tournament}
  <!-- Breadcrumb & Header -->
  <div class="page-header">
    <div class="breadcrumb">
      <a href="/tournaments">← Back to Tournaments</a>
    </div>
    <h1>
      🏆 <span class="gradient-text">{tournament.name}</span>
    </h1>
    <p>
      📅 {new Date(tournament.date).toLocaleDateString('en-US', { year: 'numeric', month: 'long', day: 'numeric' })}
      {#if tournament.description}
        · {tournament.description}
      {/if}
    </p>
    <div style="margin-top: 0.75rem;">
      <span class="badge" class:badge-active={tournament.status === 'active'} class:badge-completed={tournament.status === 'completed'} class:badge-pending={tournament.status === 'pending'}>
        {tournament.status === 'active' ? 'In Progress' : tournament.status === 'completed' ? 'Completed' : 'Pending'}
      </span>
    </div>
  </div>

  <!-- Stats -->
  <div class="grid-3 section">
    <div class="stat-card">
      <div class="stat-icon">👥</div>
      <div class="stat-value">{tournamentPlayers.length}</div>
      <div class="stat-label">Players</div>
    </div>
    <div class="stat-card">
      <div class="stat-icon">⚔️</div>
      <div class="stat-value">{totalMatches}</div>
      <div class="stat-label">Matches</div>
    </div>
    <div class="stat-card">
      <div class="stat-icon">✅</div>
      <div class="stat-value">{completedMatches}</div>
      <div class="stat-label">Completed</div>
    </div>
  </div>

  <!-- Players Section -->
  <div class="section">
    <div class="action-bar">
      <h2 class="section-title" style="margin-bottom: 0;">👥 Players</h2>
      {#if tournament.status === 'pending'}
        <button class="btn btn-primary btn-sm" onclick={openAddPlayers} id="add-players-btn" disabled={availablePlayers.length === 0}>
          ➕ Add Players
        </button>
      {/if}
    </div>

    {#if tournamentPlayers.length > 0}
      <div class="players-grid fade-in">
        {#each tournamentPlayers as player, i}
          <div class="player-card slide-up" style="animation-delay: {i * 60}ms">
            <div class="player-info">
              <div class="player-avatar" style="background: {getPlayerColor(player.name)}20; color: {getPlayerColor(player.name)}">
                {getInitials(player.name)}
              </div>
              <div>
                <div class="pc-name">{player.name}</div>
                <div class="pc-rating">⭐ {player.rating}</div>
              </div>
            </div>
            {#if tournament.status === 'pending'}
              <button class="btn btn-danger btn-sm" onclick={() => handleRemovePlayer(player.id)} title="Remove">
                ✕
              </button>
            {/if}
          </div>
        {/each}
      </div>
    {:else}
      <div class="empty-state" style="padding: 2rem;">
        <p style="color: var(--color-text-muted);">No players added yet. Add players to start the tournament.</p>
      </div>
    {/if}
  </div>

  <!-- Match Controls -->
  <div class="section">
    <h2 class="section-title">⚔️ Match System</h2>
    <div class="match-controls">
      {#if tournament.status === 'pending'}
        <button
          class="btn btn-primary btn-lg"
          onclick={handleGenerateMatches}
          disabled={tournamentPlayers.length < 2}
          id="generate-matches-btn"
        >
          🎲 Generate Random Matches
        </button>
        {#if tournamentPlayers.length < 2}
          <p class="control-hint">Add at least 2 players to generate matches.</p>
        {/if}
      {:else if tournament.status === 'active'}
        <div class="control-group">
          <button class="btn btn-success btn-lg" onclick={handleSimulateMatches} id="simulate-matches-btn">
            🎯 Simulate All Matches
          </button>
          <button class="btn btn-secondary" onclick={handleResetTournament}>
            🔄 Reset
          </button>
        </div>
        <p class="control-hint">Randomly select a winner for each match.</p>
      {:else}
        <div class="control-group">
          <button class="btn btn-secondary" onclick={handleResetTournament}>
            🔄 Reset Tournament
          </button>
        </div>
      {/if}
    </div>
  </div>

  <!-- Matches -->
  {#if tournament.matches?.length > 0}
    <div class="section">
      <h2 class="section-title">📋 Match Results</h2>
      <div class="matches-list fade-in">
        {#each tournament.matches as match, i}
          <div class="match-card slide-up" style="animation-delay: {i * 40}ms">
            <div class="match-number">#{match.matchNumber}</div>
            <div
              class="match-player"
              class:winner={match.winnerId === match.player1Id}
              class:loser={match.winnerId && match.winnerId !== match.player1Id}
            >
              <div class="player-avatar" style="background: {getPlayerColor(getPlayerName(match.player1Id))}20; color: {getPlayerColor(getPlayerName(match.player1Id))}; width: 32px; height: 32px; font-size: 0.7rem;">
                {getInitials(getPlayerName(match.player1Id))}
              </div>
              <span>{getPlayerName(match.player1Id)}</span>
              {#if match.winnerId === match.player1Id}
                <span class="winner-crown">👑</span>
              {/if}
            </div>
            <div class="match-vs">VS</div>
            <div
              class="match-player"
              class:winner={match.winnerId === match.player2Id}
              class:loser={match.winnerId && match.winnerId !== match.player2Id}
              style="justify-content: flex-end; text-align: right;"
            >
              {#if match.winnerId === match.player2Id}
                <span class="winner-crown">👑</span>
              {/if}
              <span>{getPlayerName(match.player2Id)}</span>
              <div class="player-avatar" style="background: {getPlayerColor(getPlayerName(match.player2Id))}20; color: {getPlayerColor(getPlayerName(match.player2Id))}; width: 32px; height: 32px; font-size: 0.7rem;">
                {getInitials(getPlayerName(match.player2Id))}
              </div>
            </div>
            <span class="badge" class:badge-completed={match.status === 'completed'} class:badge-pending={match.status === 'pending'} style="margin-left: var(--space-sm);">
              {match.status === 'completed' ? '✓' : '⏳'}
            </span>
          </div>
        {/each}
      </div>
    </div>
  {/if}

  <!-- Rankings -->
  {#if tournament.status === 'completed' && rankings.length > 0}
    <div class="section">
      <h2 class="section-title">🏅 Final Rankings</h2>

      <!-- Podium -->
      {#if rankings.length >= 3}
        <div class="podium fade-in">
          <!-- 2nd place -->
          <div class="podium-place silver">
            <div class="podium-avatar">
              {getInitials(rankings[1].playerName)}
            </div>
            <div class="podium-name">{rankings[1].playerName}</div>
            <div class="podium-score">{rankings[1].wins}W - {rankings[1].losses}L</div>
            <div class="podium-bar">2</div>
          </div>
          <!-- 1st place -->
          <div class="podium-place gold">
            <div class="podium-avatar">
              {getInitials(rankings[0].playerName)}
            </div>
            <div class="podium-name">{rankings[0].playerName}</div>
            <div class="podium-score">{rankings[0].wins}W - {rankings[0].losses}L</div>
            <div class="podium-bar">1</div>
          </div>
          <!-- 3rd place -->
          <div class="podium-place bronze">
            <div class="podium-avatar">
              {getInitials(rankings[2].playerName)}
            </div>
            <div class="podium-name">{rankings[2].playerName}</div>
            <div class="podium-score">{rankings[2].wins}W - {rankings[2].losses}L</div>
            <div class="podium-bar">3</div>
          </div>
        </div>
      {/if}

      <!-- Full Ranking Table -->
      <div class="table-wrapper fade-in" style="margin-top: var(--space-lg);">
        <table>
          <thead>
            <tr>
              <th>Rank</th>
              <th>Player</th>
              <th>Wins</th>
              <th>Losses</th>
              <th>Points</th>
            </tr>
          </thead>
          <tbody>
            {#each rankings as entry}
              <tr class:rank-gold={entry.rank === 1} class:rank-silver={entry.rank === 2} class:rank-bronze={entry.rank === 3}>
                <td>
                  <span class="rank-number">
                    {#if entry.rank === 1}🥇{:else if entry.rank === 2}🥈{:else if entry.rank === 3}🥉{:else}#{entry.rank}{/if}
                  </span>
                </td>
                <td>
                  <div class="player-info">
                    <div class="player-avatar" style="background: {getPlayerColor(entry.playerName)}20; color: {getPlayerColor(entry.playerName)}">
                      {getInitials(entry.playerName)}
                    </div>
                    <span style="font-weight: 600;">{entry.playerName}</span>
                  </div>
                </td>
                <td><span class="wins-text">{entry.wins}</span></td>
                <td><span class="losses-text">{entry.losses}</span></td>
                <td><span class="points-text">{entry.points}</span></td>
              </tr>
            {/each}
          </tbody>
        </table>
      </div>
    </div>
  {/if}

{:else}
  <div class="empty-state fade-in">
    <div class="icon">🏆</div>
    <h3>Tournament not found</h3>
    <a href="/tournaments" class="btn btn-primary" style="margin-top: 1rem;">Back to Tournaments</a>
  </div>
{/if}

<!-- Add Players Modal -->
{#if showAddPlayersModal}
  <div class="modal-backdrop" onclick={(e) => { if (e.target === e.currentTarget) showAddPlayersModal = false; }} role="dialog" aria-modal="true">
    <div class="modal">
      <div class="modal-header">
        <h2>➕ Add Players</h2>
        <button class="btn btn-icon btn-secondary" onclick={() => showAddPlayersModal = false}>✕</button>
      </div>

      {#if availablePlayers.length > 0}
        <p style="font-size: 0.9rem; color: var(--color-text-secondary); margin-bottom: var(--space-md);">
          Select players to add to this tournament:
        </p>
        <div class="checkbox-list">
          {#each availablePlayers as player}
            <div class="checkbox-item" onclick={() => togglePlayerSelection(player.id)}>
              <input
                type="checkbox"
                id="check-{player.id}"
                checked={selectedPlayerIds.includes(player.id)}
                onchange={() => togglePlayerSelection(player.id)}
              />
              <div class="player-info" style="pointer-events: none;">
                <div class="player-avatar" style="background: {getPlayerColor(player.name)}20; color: {getPlayerColor(player.name)}; width: 32px; height: 32px; font-size: 0.7rem;">
                  {getInitials(player.name)}
                </div>
                <label for="check-{player.id}">
                  {player.name} <span style="color: var(--color-text-muted); font-size: 0.8rem;">({player.rating})</span>
                </label>
              </div>
            </div>
          {/each}
        </div>

        <div class="modal-actions">
          <button class="btn btn-secondary" onclick={() => showAddPlayersModal = false}>Cancel</button>
          <button class="btn btn-primary" onclick={confirmAddPlayers} disabled={selectedPlayerIds.length === 0} id="confirm-add-players-btn">
            Add {selectedPlayerIds.length} Player{selectedPlayerIds.length !== 1 ? 's' : ''}
          </button>
        </div>
      {:else}
        <div class="empty-state" style="padding: 1rem;">
          <p style="color: var(--color-text-muted);">All players are already in this tournament.</p>
          <p style="font-size: 0.85rem; color: var(--color-text-muted); margin-top: 0.5rem;">
            <a href="/players">Add more players</a> first.
          </p>
        </div>
      {/if}
    </div>
  </div>
{/if}

<!-- Toasts -->
{#if toasts.length > 0}
  <div class="toast-container">
    {#each toasts as toast}
      <div class="toast toast-{toast.type}">
        {toast.message}
      </div>
    {/each}
  </div>
{/if}

<style>
  .breadcrumb {
    margin-bottom: var(--space-md);
  }

  .breadcrumb a {
    font-size: 0.9rem;
    color: var(--color-text-muted);
    transition: color var(--transition-fast);
  }

  .breadcrumb a:hover {
    color: var(--color-accent-primary-hover);
  }

  .players-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
    gap: var(--space-md);
  }

  .player-card {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: var(--space-md);
    background: var(--gradient-card);
    border: 1px solid var(--color-border);
    border-radius: var(--radius-md);
    transition: all var(--transition-base);
  }

  .player-card:hover {
    border-color: var(--color-border-hover);
  }

  .pc-name {
    font-weight: 600;
    font-size: 0.95rem;
  }

  .pc-rating {
    font-size: 0.8rem;
    color: var(--color-text-muted);
  }

  .match-controls {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    gap: var(--space-sm);
  }

  .control-group {
    display: flex;
    gap: var(--space-sm);
    align-items: center;
  }

  .control-hint {
    font-size: 0.85rem;
    color: var(--color-text-muted);
  }

  .match-number {
    font-family: var(--font-heading);
    font-weight: 700;
    font-size: 0.85rem;
    color: var(--color-text-muted);
    min-width: 32px;
  }

  .winner-crown {
    font-size: 0.9rem;
  }

  .rank-gold {
    background: rgba(245, 158, 11, 0.05);
  }

  .rank-silver {
    background: rgba(148, 163, 184, 0.05);
  }

  .rank-bronze {
    background: rgba(217, 119, 6, 0.05);
  }

  .rank-number {
    font-size: 1.2rem;
  }

  .wins-text {
    color: var(--color-accent-green);
    font-weight: 600;
  }

  .losses-text {
    color: var(--color-accent-red);
    font-weight: 600;
  }

  .points-text {
    font-weight: 700;
    font-size: 1.05rem;
    background: var(--gradient-primary);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
  }

  @media (max-width: 768px) {
    .match-card {
      flex-direction: column;
      text-align: center;
    }

    .match-player {
      justify-content: center !important;
    }
  }
</style>
