<script>
  import { getPlayers, getTournaments, getPlayerColor, getInitials } from '$lib/store.js';
  import { onMount } from 'svelte';

  let players = $state([]);
  let tournaments = $state([]);

  onMount(() => {
    players = getPlayers();
    tournaments = getTournaments();
  });

  let completedTournaments = $derived(tournaments.filter(t => t.status === 'completed'));
  let activeTournaments = $derived(tournaments.filter(t => t.status === 'active'));
  let totalMatches = $derived(tournaments.reduce((sum, t) => sum + (t.matches?.length || 0), 0));
</script>

<svelte:head>
  <title>ChessMaster - Dashboard</title>
  <meta name="description" content="Chess Tournament Management Dashboard - Overview of players, tournaments, and matches" />
</svelte:head>

<div class="page-header">
  <h1><span class="gradient-text">Dashboard</span></h1>
  <p>Welcome to ChessMaster. Manage your chess tournaments, players, and matches all in one place.</p>
</div>

<!-- Stats Grid -->
<div class="grid-3 section">
  <div class="stat-card fade-in">
    <div class="stat-icon">♟️</div>
    <div class="stat-value">{players.length}</div>
    <div class="stat-label">Players</div>
  </div>
  <div class="stat-card fade-in" style="animation-delay: 100ms">
    <div class="stat-icon">🏆</div>
    <div class="stat-value">{tournaments.length}</div>
    <div class="stat-label">Tournaments</div>
  </div>
  <div class="stat-card fade-in" style="animation-delay: 200ms">
    <div class="stat-icon">⚔️</div>
    <div class="stat-value">{totalMatches}</div>
    <div class="stat-label">Total Matches</div>
  </div>
</div>

<!-- Quick Actions -->
<div class="section">
  <h2 class="section-title">⚡ Quick Actions</h2>
  <div class="quick-actions">
    <a href="/players" class="quick-action-card">
      <span class="qa-icon">➕</span>
      <span class="qa-label">Add Player</span>
      <span class="qa-desc">Register a new chess player</span>
    </a>
    <a href="/tournaments" class="quick-action-card">
      <span class="qa-icon">🏆</span>
      <span class="qa-label">Create Tournament</span>
      <span class="qa-desc">Set up a new chess tournament</span>
    </a>
  </div>
</div>

<!-- Recent Tournaments -->
{#if tournaments.length > 0}
<div class="section">
  <h2 class="section-title">📋 Recent Tournaments</h2>
  <div class="grid-2">
    {#each tournaments.slice(-4).reverse() as tournament}
      <a href="/tournaments/{tournament.id}" class="card tournament-preview-card">
        <div class="card-header">
          <h3 class="card-title">{tournament.name}</h3>
          <span class="badge" class:badge-active={tournament.status === 'active'} class:badge-completed={tournament.status === 'completed'} class:badge-pending={tournament.status === 'pending'}>
            {tournament.status}
          </span>
        </div>
        <div class="card-subtitle">
          📅 {new Date(tournament.date).toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' })}
        </div>
        <div class="tournament-meta">
          <span>👥 {tournament.playerIds?.length || 0} players</span>
          <span>⚔️ {tournament.matches?.length || 0} matches</span>
        </div>
      </a>
    {/each}
  </div>
</div>
{/if}

<!-- Recent Players -->
{#if players.length > 0}
<div class="section">
  <h2 class="section-title">🌟 Recently Added Players</h2>
  <div class="players-preview">
    {#each players.slice(-6).reverse() as player}
      <div class="player-chip slide-up">
        <div class="player-avatar" style="background: {getPlayerColor(player.name)}20; color: {getPlayerColor(player.name)}">
          {getInitials(player.name)}
        </div>
        <div>
          <div class="chip-name">{player.name}</div>
          <div class="chip-rating">Rating: {player.rating}</div>
        </div>
      </div>
    {/each}
  </div>
</div>
{/if}

<!-- Empty state if nothing exists -->
{#if players.length === 0 && tournaments.length === 0}
<div class="empty-state fade-in">
  <div class="icon">♚</div>
  <h3>Welcome to ChessMaster!</h3>
  <p>Get started by adding players and creating your first tournament.</p>
  <div style="margin-top: 1.5rem; display: flex; gap: 1rem; justify-content: center;">
    <a href="/players" class="btn btn-primary btn-lg">Add Players</a>
    <a href="/tournaments" class="btn btn-secondary btn-lg">Create Tournament</a>
  </div>
</div>
{/if}

<style>
  .quick-actions {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
    gap: var(--space-md);
  }

  .quick-action-card {
    display: flex;
    flex-direction: column;
    gap: var(--space-xs);
    padding: var(--space-lg);
    background: var(--gradient-card);
    border: 1px solid var(--color-border);
    border-radius: var(--radius-lg);
    text-decoration: none;
    color: var(--color-text-primary);
    transition: all var(--transition-base);
  }

  .quick-action-card:hover {
    border-color: var(--color-accent-primary);
    box-shadow: var(--shadow-glow);
    transform: translateY(-3px);
    color: var(--color-text-primary);
  }

  .qa-icon {
    font-size: 2rem;
  }

  .qa-label {
    font-family: var(--font-heading);
    font-weight: 700;
    font-size: 1.1rem;
  }

  .qa-desc {
    font-size: 0.85rem;
    color: var(--color-text-muted);
  }

  .tournament-preview-card {
    text-decoration: none;
    color: inherit;
    cursor: pointer;
  }

  .tournament-preview-card:hover {
    color: inherit;
  }

  .tournament-meta {
    display: flex;
    gap: var(--space-md);
    margin-top: var(--space-md);
    font-size: 0.85rem;
    color: var(--color-text-secondary);
  }

  .players-preview {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
    gap: var(--space-md);
  }

  .player-chip {
    display: flex;
    align-items: center;
    gap: var(--space-sm);
    padding: var(--space-md);
    background: var(--gradient-card);
    border: 1px solid var(--color-border);
    border-radius: var(--radius-md);
    transition: all var(--transition-base);
  }

  .player-chip:hover {
    border-color: var(--color-border-hover);
    transform: translateY(-1px);
  }

  .chip-name {
    font-weight: 600;
    font-size: 0.95rem;
  }

  .chip-rating {
    font-size: 0.8rem;
    color: var(--color-text-muted);
  }
</style>
