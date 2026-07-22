<script>
  import { onMount } from 'svelte';
  import { getPlayers, getTournaments } from '../api';
  import { Trophy, Users, Swords, Calendar, Award, Star, Search, CheckCircle } from 'lucide-svelte';

  export let onSelectTournament; // Callback to view a tournament
  export let onSwitchTab; // Callback to switch active tabs

  let players = [];
  let tournaments = [];
  let searchQuery = '';

  // Stats variables
  let totalPlayers = 0;
  let activeTournaments = 0;
  let completedTournaments = 0;
  let highestRating = 1200;
  let topPlayerName = 'N/A';

  onMount(async () => {
    await loadData();
  });

  async function loadData() {
    try {
      players = await getPlayers();
      tournaments = await getTournaments();

      // Calculate Stats
      totalPlayers = players.length;
      activeTournaments = tournaments.filter(t => t.status === 'active').length;
      completedTournaments = tournaments.filter(t => t.status === 'completed').length;
      
      if (totalPlayers > 0) {
        highestRating = players[0].rating;
        topPlayerName = players[0].name;
      }
    } catch (err) {
      console.error(err);
    }
  }

  // Filter players list based on search
  $: filteredPlayers = players.filter(p => 
    p.name.toLowerCase().includes(searchQuery.toLowerCase())
  );

  function calculateWinRate(p) {
    const total = p.wins + p.losses + p.draws;
    if (total === 0) return '0%';
    const pct = ((p.wins + p.draws * 0.5) / total) * 100;
    return `${pct.toFixed(0)}%`;
  }
</script>

<div class="leaderboard-container fade-in-up">
  <div class="header-section">
    <div>
      <h2 class="section-title">Championship Dashboard</h2>
      <p class="section-subtitle">Lifetime standings, active stats, and historical match archives.</p>
    </div>
  </div>

  <!-- Stats Cards Grid -->
  <div class="stats-grid mt-4">
    <div class="glass-panel stat-card">
      <div class="stat-icon icon-blue">
        <Users size={20} />
      </div>
      <div class="stat-info">
        <span class="stat-value">{totalPlayers}</span>
        <span class="stat-label">Competitors</span>
      </div>
    </div>

    <div class="glass-panel stat-card">
      <div class="stat-icon icon-yellow">
        <Swords size={20} />
      </div>
      <div class="stat-info">
        <span class="stat-value">{activeTournaments}</span>
        <span class="stat-label">Active Arenas</span>
      </div>
    </div>

    <div class="glass-panel stat-card">
      <div class="stat-icon icon-green">
        <CheckCircle size={20} />
      </div>
      <div class="stat-info">
        <span class="stat-value">{completedTournaments}</span>
        <span class="stat-label">Tournaments Done</span>
      </div>
    </div>

    <div class="glass-panel stat-card">
      <div class="stat-icon icon-gold">
        <Award size={20} />
      </div>
      <div class="stat-info">
        <span class="stat-value">{highestRating}</span>
        <span class="stat-label">Peak ELO ({topPlayerName})</span>
      </div>
    </div>
  </div>

  <!-- Main Split Dashboard Layout -->
  <div class="dashboard-split mt-4">
    <!-- Left Column: Global Leaderboard & Top Podiums -->
    <div class="left-col">
      <!-- Lifetime Podium -->
      <div class="glass-panel podium-section">
        <h3 class="panel-title"><Star size={18} /> Hall of Fame</h3>
        
        {#if players.length === 0}
          <div class="empty-state">
            <p>No players registered yet.</p>
            <button class="btn btn-primary mt-2" on:click={() => onSwitchTab('players')}>
              Register Competitors
            </button>
          </div>
        {:else}
          <div class="podium-display mt-4">
            <!-- 2nd Place (Silver) -->
            {#if players[1]}
              <div class="podium-item item-2">
                <span class="podium-emoji">🥈</span>
                <span class="podium-name">{players[1].name}</span>
                <span class="podium-elo">{players[1].rating} ELO</span>
              </div>
            {/if}

            <!-- 1st Place (Gold) -->
            {#if players[0]}
              <div class="podium-item item-1">
                <span class="podium-emoji">🥇</span>
                <span class="podium-name">{players[0].name}</span>
                <span class="podium-elo gold-glow">{players[0].rating} ELO</span>
              </div>
            {/if}

            <!-- 3rd Place (Bronze) -->
            {#if players[2]}
              <div class="podium-item item-3">
                <span class="podium-emoji">🥉</span>
                <span class="podium-name">{players[2].name}</span>
                <span class="podium-elo">{players[2].rating} ELO</span>
              </div>
            {/if}
          </div>
        {/if}
      </div>

      <!-- Player List Table -->
      <div class="glass-panel list-section mt-4">
        <div class="list-header">
          <h3 class="panel-title"><Trophy size={18} /> Global Rankings</h3>
          <div class="search-box">
            <Search size={16} class="search-icon" />
            <input 
              type="text" 
              class="form-input search-input" 
              placeholder="Search competitors..." 
              bind:value={searchQuery}
            />
          </div>
        </div>

        {#if filteredPlayers.length === 0}
          <div class="empty-state">
            <p>No players match "{searchQuery}"</p>
          </div>
        {:else}
          <div class="table-container mt-4">
            <table class="custom-table">
              <thead>
                <tr>
                  <th>Rank</th>
                  <th>Name</th>
                  <th>ELO Rating</th>
                  <th class="text-center">W / D / L</th>
                  <th class="text-center">Win Rate</th>
                </tr>
              </thead>
              <tbody>
                {#each filteredPlayers as player, index}
                  <tr>
                    <td>
                      <span class="rank-indicator {index === 0 ? 'g-1' : index === 1 ? 'g-2' : index === 2 ? 'g-3' : ''}">
                        {index + 1}
                      </span>
                    </td>
                    <td class="player-name">{player.name}</td>
                    <td class="player-rating">{player.rating}</td>
                    <td class="text-center record-col">
                      <span class="win">{player.wins}</span>
                      <span class="sep">-</span>
                      <span class="draw">{player.draws}</span>
                      <span class="sep">-</span>
                      <span class="loss">{player.losses}</span>
                    </td>
                    <td class="text-center">
                      <span class="rate-badge">{calculateWinRate(player)}</span>
                    </td>
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
        {/if}
      </div>
    </div>

    <!-- Right Column: Recent Activity & Actions -->
    <div class="right-col">
      <div class="glass-panel tournaments-section">
        <div class="list-header">
          <h3 class="panel-title"><Calendar size={18} /> Arenas & Cups</h3>
          <button class="btn btn-secondary btn-sm" on:click={() => onSwitchTab('tournaments')}>
            Manage
          </button>
        </div>

        {#if tournaments.length === 0}
          <div class="empty-state mt-4">
            <p>No tournaments scheduled yet.</p>
            <button class="btn btn-primary btn-sm mt-3" on:click={() => onSwitchTab('tournaments')}>
              Create Tournament
            </button>
          </div>
        {:else}
          <div class="recent-tournaments-list mt-4">
            {#each tournaments.slice(0, 5) as t}
              <div class="t-card">
                <div class="t-info">
                  <span class="t-name">{t.name}</span>
                  <span class="t-date"><Calendar size={12} /> {t.date}</span>
                </div>
                <div class="t-actions">
                  <span class="badge badge-{t.status}">{t.status}</span>
                  {#if t.status !== 'draft'}
                    <button class="btn btn-primary btn-sm" on:click={() => onSelectTournament(t.id)}>
                      View
                    </button>
                  {/if}
                </div>
              </div>
            {/each}
            {#if tournaments.length > 5}
              <button class="btn btn-secondary w-100 mt-2" on:click={() => onSwitchTab('tournaments')}>
                Show All Arenas ({tournaments.length})
              </button>
            {/if}
          </div>
        {/if}
      </div>
    </div>
  </div>
</div>

<style>
  .leaderboard-container {
    max-width: 1200px;
    margin: 40px auto;
    padding: 0 20px;
  }

  .header-section {
    margin-bottom: 30px;
  }

  .section-title {
    font-size: 2rem;
    background: linear-gradient(135deg, white, var(--text-secondary));
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }

  .section-subtitle {
    color: var(--text-secondary);
    margin-top: 4px;
  }

  .mt-2 { margin-top: 8px; }
  .mt-3 { margin-top: 12px; }
  .mt-4 { margin-top: 20px; }
  .w-100 { width: 100%; }

  /* Stats Grid */
  .stats-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
    gap: 20px;
  }

  .stat-card {
    display: flex;
    align-items: center;
    gap: 16px;
    padding: 20px;
  }

  .stat-icon {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 48px;
    height: 48px;
    border-radius: var(--radius-md);
    box-shadow: var(--shadow-sm);
  }

  .icon-blue { background: rgba(99, 102, 241, 0.15); color: var(--primary); }
  .icon-yellow { background: rgba(245, 158, 11, 0.15); color: var(--accent); }
  .icon-green { background: rgba(16, 185, 129, 0.15); color: var(--success); }
  .icon-gold { background: linear-gradient(135deg, rgba(255, 215, 0, 0.2), rgba(245, 158, 11, 0.15)); color: #ffd700; }

  .stat-info {
    display: flex;
    flex-direction: column;
  }

  .stat-value {
    font-family: var(--font-heading);
    font-size: 1.6rem;
    font-weight: 800;
    line-height: 1.2;
  }

  .stat-label {
    font-size: 0.85rem;
    color: var(--text-secondary);
    font-weight: 500;
  }

  /* Dashboard Split Layout */
  .dashboard-split {
    display: grid;
    grid-template-columns: 1fr 400px;
    gap: 30px;
    align-items: start;
  }

  .panel-title {
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 1.2rem;
    font-weight: 600;
  }

  /* Podium Display */
  .podium-display {
    display: flex;
    justify-content: space-around;
    align-items: flex-end;
    background: rgba(0, 0, 0, 0.15);
    border: 1px solid var(--glass-border);
    padding: 20px 10px;
    border-radius: var(--radius-md);
  }

  .podium-item {
    display: flex;
    flex-direction: column;
    align-items: center;
    text-align: center;
    flex: 1;
    max-width: 130px;
  }

  .podium-emoji {
    font-size: 2.2rem;
    filter: drop-shadow(0 4px 8px rgba(0, 0, 0, 0.2));
  }

  .podium-name {
    font-weight: 700;
    font-size: 0.9rem;
    margin-top: 4px;
    color: var(--text-primary);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    width: 100%;
  }

  .podium-elo {
    font-size: 0.8rem;
    font-weight: bold;
    color: var(--accent);
    margin-top: 2px;
  }

  .gold-glow {
    color: #ffd700;
    text-shadow: 0 0 8px rgba(255, 215, 0, 0.3);
  }

  .item-1 { transform: scale(1.1) translateY(-6px); }

  /* Global rankings table */
  .list-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 16px;
  }

  .search-box {
    display: flex;
    align-items: center;
    background: rgba(0, 0, 0, 0.25);
    border: 1px solid var(--glass-border);
    border-radius: var(--radius-md);
    padding: 4px 12px;
    width: 240px;
  }

  .search-icon {
    color: var(--text-secondary);
    margin-right: 8px;
  }

  .search-input {
    border: none !important;
    background: transparent !important;
    padding: 4px 0 !important;
    font-size: 0.85rem;
    box-shadow: none !important;
  }

  .rank-indicator {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 24px;
    height: 24px;
    border-radius: 50%;
    font-weight: 800;
    font-size: 0.8rem;
    background: rgba(255, 255, 255, 0.05);
    color: var(--text-secondary);
  }

  .rank-indicator.g-1 { background: #ffd700; color: #0b0f19; }
  .rank-indicator.g-2 { background: #cbd5e1; color: #0b0f19; }
  .rank-indicator.g-3 { background: #b45309; color: white; }

  .player-name {
    font-weight: 600;
  }

  .player-rating {
    font-family: monospace;
    font-weight: bold;
    color: var(--accent);
  }

  .record-col {
    font-size: 0.9rem;
    font-family: monospace;
  }

  .record-col .win { color: var(--success); font-weight: 600; }
  .record-col .loss { color: var(--error); font-weight: 600; }
  .record-col .draw { color: var(--text-secondary); }
  .record-col .sep { color: rgba(255, 255, 255, 0.1); margin: 0 3px; }

  .rate-badge {
    background: rgba(255, 255, 255, 0.04);
    border: 1px solid rgba(255, 255, 255, 0.06);
    padding: 2px 8px;
    border-radius: var(--radius-sm);
    font-size: 0.8rem;
    font-weight: 500;
    color: var(--text-secondary);
  }

  /* Tournaments Side list */
  .recent-tournaments-list {
    display: flex;
    flex-direction: column;
    gap: 12px;
  }

  .t-card {
    display: flex;
    justify-content: space-between;
    align-items: center;
    background: rgba(0, 0, 0, 0.15);
    border: 1px solid var(--glass-border);
    border-radius: var(--radius-md);
    padding: 12px 16px;
    transition: var(--transition-smooth);
  }

  .t-card:hover {
    border-color: rgba(255, 255, 255, 0.1);
    background: rgba(255, 255, 255, 0.02);
  }

  .t-info {
    display: flex;
    flex-direction: column;
    gap: 4px;
    flex: 1;
    margin-right: 12px;
    overflow: hidden;
  }

  .t-name {
    font-weight: 700;
    font-size: 0.95rem;
    color: var(--text-primary);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .t-date {
    display: flex;
    align-items: center;
    gap: 4px;
    font-size: 0.75rem;
    color: var(--text-muted);
  }

  .t-actions {
    display: flex;
    align-items: center;
    gap: 8px;
    flex-shrink: 0;
  }

  .btn-sm {
    padding: 6px 12px;
    font-size: 0.8rem;
  }

  .empty-state {
    padding: 40px 20px;
    text-align: center;
    color: var(--text-secondary);
  }

  @media (max-width: 900px) {
    .dashboard-split {
      grid-template-columns: 1fr;
    }
  }
</style>
