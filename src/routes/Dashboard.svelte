<script>
  import { playerStore } from '../stores/playerStore.js';
  import { tournamentStore, getTodayDateString } from '../stores/tournamentStore.js';
  import { matchStore, rankingsStore } from '../stores/matchStore.js';
  import { routeStore } from '../stores/routeStore.js';
  import Card from '../components/UI/Card.svelte';
  import Badge from '../components/UI/Badge.svelte';
  import Icon from '../components/UI/Icon.svelte';
  import Button from '../components/UI/Button.svelte';

  // Stats calculation
  let totalPlayers = $derived($playerStore.length);
  let totalTournaments = $derived($tournamentStore.length);
  let totalMatches = $derived($matchStore.length);

  // Current global rankings leader
  let currentLeader = $derived.by(() => {
    if ($rankingsStore.length > 0) {
      return $rankingsStore[0];
    }
    return null;
  });

  // Derived tournaments list with status
  let tournamentsWithStatus = $derived(
    tournamentStore.getTournamentsWithStatus($matchStore)
  );

  // Next upcoming tournament
  let upcomingTournament = $derived.by(() => {
    const today = getTodayDateString();
    const upcoming = tournamentsWithStatus.filter(t => t.status === 'Upcoming');
    // Sort by date ascending (closest date first)
    upcoming.sort((a, b) => a.date.localeCompare(b.date));
    return upcoming.length > 0 ? upcoming[0] : null;
  });

  // Recent 4 finished matches
  let recentMatches = $derived.by(() => {
    const finished = $matchStore.filter(m => m.winnerId !== null);
    // Sort by date descending, round desc, board desc
    finished.sort((a, b) => {
      if (b.date !== a.date) return b.date.localeCompare(a.date);
      if (b.round !== a.round) return b.round - a.round;
      return b.matchNumber - a.matchNumber;
    });
    return finished.slice(0, 4);
  });

  // Active / Ongoing tournaments
  let activeTournaments = $derived.by(() => {
    return tournamentsWithStatus.filter(t => t.status === 'Ongoing').slice(0, 3);
  });

  // Map player IDs to player names
  let playerMap = $derived.by(() => {
    const map = {};
    $playerStore.forEach(p => {
      map[p.id] = p.name;
    });
    return map;
  });

  function getPlayerName(id) {
    if (!id) return 'Bye';
    return playerMap[id] || 'Unknown';
  }

  function getStatusVariant(status) {
    switch (status) {
      case 'Upcoming': return 'warning';
      case 'Ongoing': return 'success';
      case 'Completed': return 'neutral';
      default: return 'info';
    }
  }

  function navigateTo(route) {
    routeStore.set(route);
  }
</script>

<div class="dashboard-page">
  <!-- Page Header -->
  <div class="page-header">
    <h1 class="page-title">Chess Tournament Administrator</h1>
    <p class="page-subtitle">Welcome back! Here is an overview of the players, standings, and tournament proceedings.</p>
  </div>

  <!-- Stat Cards Grid -->
  <div class="stats-grid">
    <!-- Total Players -->
    <Card class="stat-card stat-card-players">
      <div class="stat-inner">
        <div class="stat-info">
          <span class="stat-label">Total Players</span>
          <span class="stat-value">{totalPlayers}</span>
        </div>
        <div class="stat-icon-wrapper p-icon">
          <Icon name="players" size={24} />
        </div>
      </div>
      <button class="stat-footer-btn" onclick={() => navigateTo('players')}>
        Manage Players <Icon name="chevron-right" size={14} />
      </button>
    </Card>

    <!-- Total Tournaments -->
    <Card class="stat-card stat-card-tournaments">
      <div class="stat-inner">
        <div class="stat-info">
          <span class="stat-label">Total Tournaments</span>
          <span class="stat-value">{totalTournaments}</span>
        </div>
        <div class="stat-icon-wrapper t-icon">
          <Icon name="tournaments" size={24} />
        </div>
      </div>
      <button class="stat-footer-btn" onclick={() => navigateTo('tournaments')}>
        Schedule Events <Icon name="chevron-right" size={14} />
      </button>
    </Card>

    <!-- Total Matches -->
    <Card class="stat-card stat-card-matches">
      <div class="stat-inner">
        <div class="stat-info">
          <span class="stat-label">Matches Generated</span>
          <span class="stat-value">{totalMatches}</span>
        </div>
        <div class="stat-icon-wrapper m-icon">
          <Icon name="matches" size={24} />
        </div>
      </div>
      <button class="stat-footer-btn" onclick={() => navigateTo('matches')}>
        Match Workspaces <Icon name="chevron-right" size={14} />
      </button>
    </Card>

    <!-- Global Leader -->
    <Card class="stat-card stat-card-leader">
      <div class="stat-inner">
        <div class="stat-info">
          <span class="stat-label">Global Leader</span>
          <span class="stat-value name-value">
            {currentLeader ? currentLeader.name : 'No leader'}
          </span>
        </div>
        <div class="stat-icon-wrapper l-icon">
          <Icon name="rankings" size={24} />
        </div>
      </div>
      <button class="stat-footer-btn" onclick={() => navigateTo('rankings')}>
        Standings Leaderboard <Icon name="chevron-right" size={14} />
      </button>
    </Card>
  </div>

  <!-- Second Row Grid (Details and Upcoming) -->
  <div class="dashboard-grid">
    <!-- Left Column: Ongoing & Next Upcoming Tournament -->
    <div class="grid-left-col">
      <!-- Upcoming Tournament Card -->
      <Card class="upcoming-card shadow-sm">
        <h3 class="panel-title">
          <Icon name="calendar" size={18} color="var(--primary)" />
          Upcoming Event
        </h3>
        {#if upcomingTournament}
          <div class="upcoming-details">
            <h4 class="upcoming-name">{upcomingTournament.name}</h4>
            <div class="upcoming-meta-row">
              <span class="meta-pill">
                <Icon name="calendar" size={14} />
                {upcomingTournament.date}
              </span>
              <span class="meta-pill">
                <Icon name="map-pin" size={14} />
                {upcomingTournament.location}
              </span>
              <span class="meta-pill">
                <Icon name="players" size={14} />
                {upcomingTournament.playerIds.length} Registered
              </span>
            </div>
            <div class="action-row">
              <Button size="sm" onclick={() => navigateTo('tournaments')}>
                Manage Tournament
              </Button>
            </div>
          </div>
        {:else}
          <div class="empty-dashboard-panel">
            <p>No upcoming tournaments scheduled.</p>
            <Button size="sm" onclick={() => navigateTo('tournaments')}>
              Schedule Event
            </Button>
          </div>
        {/if}
      </Card>

      <!-- Active Events list -->
      <Card class="active-events-card shadow-sm">
        <h3 class="panel-title">
          <Icon name="tournaments" size={18} color="var(--success)" />
          Ongoing Tournaments ({activeTournaments.length})
        </h3>
        {#if activeTournaments.length === 0}
          <p class="empty-panel-text">No tournaments are currently in progress.</p>
        {:else}
          <div class="active-list">
            {#each activeTournaments as t (t.id)}
              <div class="active-event-row">
                <div class="event-info">
                  <span class="event-name">{t.name}</span>
                  <span class="event-date">{t.date} | {t.location}</span>
                </div>
                <Badge variant="success">Ongoing</Badge>
              </div>
            {/each}
          </div>
        {/if}
      </Card>
    </div>

    <!-- Right Column: Recent Matches -->
    <div class="grid-right-col">
      <Card class="recent-matches-card shadow-sm">
        <h3 class="panel-title">
          <Icon name="matches" size={18} color="var(--primary)" />
          Recent Game Results
        </h3>
        
        {#if recentMatches.length === 0}
          <div class="empty-dashboard-panel">
            <p>No matches completed yet.</p>
            <Button size="sm" variant="secondary" onclick={() => navigateTo('matches')}>
              Go to Match Manager
            </Button>
          </div>
        {:else}
          <div class="recent-list">
            {#each recentMatches as match (match.id)}
              <div class="recent-match-row">
                <div class="match-pairing">
                  <span class="p-name {match.winnerId === match.player1Id ? 'bold' : ''}">
                    {getPlayerName(match.player1Id)}
                  </span>
                  <span class="vs">vs</span>
                  <span class="p-name {match.winnerId === match.player2Id ? 'bold' : ''}">
                    {getPlayerName(match.player2Id)}
                  </span>
                </div>

                <div class="match-outcome">
                  {#if match.winnerId === 'draw'}
                    <Badge variant="neutral">Draw</Badge>
                  {:else if match.winnerId === 'bye'}
                    <Badge variant="info">Bye Win</Badge>
                  {:else}
                    <Badge variant="success">
                      Won: {getPlayerName(match.winnerId)}
                    </Badge>
                  {/if}
                </div>
              </div>
            {/each}
          </div>
        {/if}
      </Card>
    </div>
  </div>
</div>

<style>
  .dashboard-page {
    width: 100%;
    display: flex;
    flex-direction: column;
    gap: 2rem;
  }

  .stats-grid {
    display: grid;
    grid-template-columns: repeat(1, 1fr);
    gap: 1.5rem;
  }

  @media (min-width: 640px) {
    .stats-grid {
      grid-template-columns: repeat(2, 1fr);
    }
  }

  @media (min-width: 1024px) {
    .stats-grid {
      grid-template-columns: repeat(4, 1fr);
    }
  }

  :global(.stat-card) {
    padding: 1.25rem !important;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    height: 140px;
    border-radius: var(--radius-lg);
  }

  .stat-inner {
    display: flex;
    align-items: flex-start;
    justify-content: space-between;
    width: 100%;
  }

  .stat-info {
    display: flex;
    flex-direction: column;
    gap: 0.25rem;
    max-width: 70%;
  }

  .stat-label {
    font-size: 0.8125rem;
    font-weight: 600;
    color: var(--text-secondary);
    text-transform: uppercase;
    letter-spacing: 0.05em;
  }

  .stat-value {
    font-size: 1.875rem;
    font-weight: 700;
    color: var(--text-primary);
  }

  .stat-value.name-value {
    font-size: 1.125rem;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    margin-top: 0.25rem;
  }

  .stat-icon-wrapper {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 44px;
    height: 44px;
    border-radius: var(--radius-md);
  }

  .p-icon { background-color: rgba(79, 70, 229, 0.08); color: #4f46e5; }
  .t-icon { background-color: rgba(16, 185, 129, 0.08); color: #10b981; }
  .m-icon { background-color: rgba(14, 165, 233, 0.08); color: #0ea5e9; }
  .l-icon { background-color: rgba(245, 158, 11, 0.08); color: #f59e0b; }

  .stat-footer-btn {
    display: flex;
    align-items: center;
    gap: 0.25rem;
    padding: 0;
    margin: 0;
    background: transparent;
    border: none;
    cursor: pointer;
    font-family: inherit;
    font-size: 0.8125rem;
    font-weight: 600;
    color: var(--primary);
    transition: color 0.2s;
    align-self: flex-start;
  }

  .stat-footer-btn:hover {
    color: var(--primary-hover);
  }

  /* Two column workspace */
  .dashboard-grid {
    display: grid;
    grid-template-columns: 1fr;
    gap: 1.5rem;
  }

  @media (min-width: 1024px) {
    .dashboard-grid {
      grid-template-columns: 3fr 2fr;
    }
  }

  .grid-left-col {
    display: flex;
    flex-direction: column;
    gap: 1.5rem;
  }

  .panel-title {
    margin: 0 0 1.25rem 0;
    font-size: 1rem;
    font-weight: 700;
    display: flex;
    align-items: center;
    gap: 0.5rem;
    border-bottom: 1px solid var(--border-color);
    padding-bottom: 0.5rem;
  }

  .upcoming-details {
    display: flex;
    flex-direction: column;
    gap: 1rem;
  }

  .upcoming-name {
    margin: 0;
    font-size: 1.25rem;
    font-weight: 700;
    color: var(--text-primary);
  }

  .upcoming-meta-row {
    display: flex;
    gap: 0.75rem;
    flex-wrap: wrap;
  }

  .meta-pill {
    display: inline-flex;
    align-items: center;
    gap: 0.375rem;
    font-size: 0.8125rem;
    color: var(--text-secondary);
    background-color: var(--bg-card-secondary);
    padding: 0.375rem 0.625rem;
    border-radius: var(--radius-sm);
  }

  .empty-dashboard-panel {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 2rem 1rem;
    text-align: center;
    color: var(--text-secondary);
    font-size: 0.875rem;
    gap: 0.75rem;
  }

  .empty-dashboard-panel p {
    margin: 0;
  }

  .active-list, .recent-list {
    display: flex;
    flex-direction: column;
    gap: 0.75rem;
  }

  .active-event-row, .recent-match-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0.75rem 1rem;
    background-color: var(--bg-card-secondary);
    border-radius: var(--radius-md);
    gap: 1rem;
  }

  .event-info {
    display: flex;
    flex-direction: column;
    gap: 0.125rem;
  }

  .event-name {
    font-weight: 600;
    font-size: 0.9375rem;
    color: var(--text-primary);
  }

  .event-date {
    font-size: 0.75rem;
    color: var(--text-muted);
  }

  .empty-panel-text {
    font-size: 0.875rem;
    color: var(--text-secondary);
    font-style: italic;
    margin: 0;
  }

  /* Matches rows */
  .match-pairing {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    font-size: 0.875rem;
  }

  .p-name {
    color: var(--text-primary);
  }

  .p-name.bold {
    font-weight: 700;
    color: var(--primary);
  }

  .vs {
    font-size: 0.75rem;
    color: var(--text-muted);
    font-style: italic;
  }

  .match-outcome {
    flex-shrink: 0;
  }
</style>
