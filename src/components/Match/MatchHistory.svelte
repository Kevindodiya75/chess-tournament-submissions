<script>
  import { matchStore } from '../../stores/matchStore.js';
  import { tournamentStore } from '../../stores/tournamentStore.js';
  import { playerStore } from '../../stores/playerStore.js';
  import Table from '../UI/Table.svelte';
  import Badge from '../UI/Badge.svelte';
  import Button from '../UI/Button.svelte';
  import Icon from '../UI/Icon.svelte';
  import EmptyState from '../UI/EmptyState.svelte';

  // Filters state
  let tournamentIdFilter = $state('');
  let roundFilter = $state('');
  let statusFilter = $state('all'); // 'all' | 'pending' | 'draw' | 'bye' | 'completed'

  // Pagination state
  let currentPage = $state(1);
  const itemsPerPage = 10;

  // Watch filters to reset page
  $effect(() => {
    const _t = tournamentIdFilter;
    const _r = roundFilter;
    const _s = statusFilter;
    currentPage = 1;
  });

  // Get tournaments map and list
  let tournaments = $derived($tournamentStore);
  let tournamentMap = $derived.by(() => {
    const map = {};
    tournaments.forEach(t => {
      map[t.id] = t.name;
    });
    return map;
  });

  // Get players map
  let playerMap = $derived.by(() => {
    const map = {};
    $playerStore.forEach(p => {
      map[p.id] = p;
    });
    return map;
  });

  function getPlayerName(id) {
    if (!id) return 'Bye';
    return playerMap[id]?.name || 'Unknown';
  }

  function getTournamentName(id) {
    return tournamentMap[id] || 'Unknown Tournament';
  }

  // Filter matches
  let filteredMatches = $derived.by(() => {
    let result = [...$matchStore];

    // Filter by Tournament
    if (tournamentIdFilter) {
      result = result.filter(m => m.tournamentId === tournamentIdFilter);
    }

    // Filter by Round
    if (roundFilter) {
      result = result.filter(m => m.round === Number(roundFilter));
    }

    // Filter by Winner Status
    if (statusFilter !== 'all') {
      if (statusFilter === 'pending') {
        result = result.filter(m => m.winnerId === null);
      } else if (statusFilter === 'draw') {
        result = result.filter(m => m.winnerId === 'draw');
      } else if (statusFilter === 'bye') {
        result = result.filter(m => m.winnerId === 'bye');
      } else if (statusFilter === 'completed') {
        result = result.filter(m => m.winnerId !== null && m.winnerId !== 'bye' && m.winnerId !== 'draw');
      }
    }

    // Sort: Date desc, Tournament, Round desc, board asc
    result.sort((a, b) => {
      if (b.date !== a.date) return b.date.localeCompare(a.date);
      if (b.round !== a.round) return b.round - a.round;
      return a.matchNumber - b.matchNumber;
    });

    return result;
  });

  // Paginate matches
  let totalPages = $derived(Math.max(1, Math.ceil(filteredMatches.length / itemsPerPage)));
  let displayedMatches = $derived.by(() => {
    const start = (currentPage - 1) * itemsPerPage;
    return filteredMatches.slice(start, start + itemsPerPage);
  });

  // Available rounds for chosen tournament filter dropdown
  let availableRounds = $derived.by(() => {
    let matches = $matchStore;
    if (tournamentIdFilter) {
      matches = matches.filter(m => m.tournamentId === tournamentIdFilter);
    }
    const rounds = new Set(matches.map(m => m.round));
    return Array.from(rounds).sort((a, b) => a - b);
  });

  const tableHeaders = [
    { key: 'tournament', label: 'Tournament' },
    { key: 'round', label: 'Round', align: 'center', width: '80px' },
    { key: 'match', label: 'Board', align: 'center', width: '80px' },
    { key: 'pairings', label: 'Matchup (Player 1 VS Player 2)' },
    { key: 'winner', label: 'Outcome' },
    { key: 'date', label: 'Date', width: '120px' }
  ];
</script>

<div class="match-history-section">
  <!-- Filters Panel -->
  <div class="filters-card">
    <div class="filters-row">
      <!-- Tournament filter -->
      <div class="filter-group">
        <label for="history-tournament" class="filter-label">Tournament</label>
        <select id="history-tournament" bind:value={tournamentIdFilter} class="form-select select-sm">
          <option value="">All Tournaments</option>
          {#each tournaments as t}
            <option value={t.id}>{t.name}</option>
          {/each}
        </select>
      </div>

      <!-- Round filter -->
      <div class="filter-group select-round">
        <label for="history-round" class="filter-label">Round</label>
        <select id="history-round" bind:value={roundFilter} class="form-select select-sm">
          <option value="">All Rounds</option>
          {#each availableRounds as r}
            <option value={r}>Round {r}</option>
          {/each}
        </select>
      </div>

      <!-- Winner Status filter -->
      <div class="filter-group select-status">
        <label for="history-status" class="filter-label">Outcome Status</label>
        <select id="history-status" bind:value={statusFilter} class="form-select select-sm">
          <option value="all">All Outcomes</option>
          <option value="pending">Pending</option>
          <option value="completed">Decided (Win/Loss)</option>
          <option value="draw">Draws</option>
          <option value="bye">Byes</option>
        </select>
      </div>
    </div>
  </div>

  <!-- Matches Table -->
  {#if filteredMatches.length === 0}
    <EmptyState
      title="No matches found"
      description="No matchups correspond to your active filters. Try clearing some selections."
      icon="matches"
    />
  {:else}
    <div class="table-card shadow-sm">
      <Table headers={tableHeaders}>
        {#each displayedMatches as match (match.id)}
          <tr>
            <td>
              <span class="t-name-cell" title={getTournamentName(match.tournamentId)}>
                {getTournamentName(match.tournamentId)}
              </span>
            </td>
            <td style="text-align: center;">
              <span class="round-index-badge">R{match.round}</span>
            </td>
            <td style="text-align: center; font-variant-numeric: tabular-nums;">
              #{match.matchNumber}
            </td>
            <td>
              <div class="pairing-container">
                <span class="player1-name {match.winnerId === match.player1Id ? 'txt-winner' : ''}">
                  {getPlayerName(match.player1Id)}
                </span>
                <span class="vs-txt">vs</span>
                {#if match.player2Id === null}
                  <span class="player2-name bye-txt-italic">Bye</span>
                {:else}
                  <span class="player2-name {match.winnerId === match.player2Id ? 'txt-winner' : ''}">
                    {getPlayerName(match.player2Id)}
                  </span>
                {/if}
              </div>
            </td>
            <td>
              <div class="winner-outcome-cell">
                {#if match.winnerId === null}
                  <Badge variant="warning">Pending</Badge>
                {:else if match.winnerId === 'draw'}
                  <Badge variant="neutral">Draw</Badge>
                {:else if match.winnerId === 'bye'}
                  <Badge variant="info">Bye Win</Badge>
                {:else}
                  <Badge variant="success">
                    Winner: {getPlayerName(match.winnerId)}
                  </Badge>
                {/if}
              </div>
            </td>
            <td class="muted-date-cell">
              {match.date}
            </td>
          </tr>
        {/each}
      </Table>

      <!-- Pagination -->
      {#if totalPages > 1}
        <div class="pagination">
          <span class="pagination-info">
            Showing Page <strong>{currentPage}</strong> of {totalPages} ({filteredMatches.length} matches)
          </span>
          
          <div class="pagination-buttons">
            <Button
              variant="secondary"
              size="sm"
              disabled={currentPage === 1}
              onclick={() => currentPage--}
            >
              <Icon name="chevron-left" size={16} />
              Prev
            </Button>
            <Button
              variant="secondary"
              size="sm"
              disabled={currentPage === totalPages}
              onclick={() => currentPage++}
            >
              Next
              <Icon name="chevron-right" size={16} />
            </Button>
          </div>
        </div>
      {/if}
    </div>
  {/if}
</div>

<style>
  .match-history-section {
    display: flex;
    flex-direction: column;
    gap: 1.5rem;
    width: 100%;
  }

  .filters-card {
    background-color: var(--bg-card);
    border: 1px solid var(--border-color);
    border-radius: var(--radius-lg);
    padding: 1.25rem;
  }

  .filters-row {
    display: flex;
    gap: 1rem;
    align-items: center;
    flex-wrap: wrap;
  }

  .filter-group {
    display: flex;
    flex-direction: column;
    gap: 0.375rem;
    flex-grow: 1;
  }

  .filter-group.select-round {
    flex-grow: 0;
    min-width: 120px;
  }

  .filter-group.select-status {
    flex-grow: 0;
    min-width: 150px;
  }

  .filter-label {
    font-size: 0.75rem;
    font-weight: 600;
    color: var(--text-secondary);
    text-transform: uppercase;
    letter-spacing: 0.05em;
  }

  .select-sm {
    padding: 0.5rem 0.75rem;
    font-size: 0.875rem;
  }

  .table-card {
    background-color: var(--bg-card);
    border-radius: var(--radius-lg);
    overflow: hidden;
  }

  .t-name-cell {
    font-weight: 600;
    display: inline-block;
    max-width: 160px;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    vertical-align: middle;
  }

  .round-index-badge {
    background-color: var(--primary-alpha);
    color: var(--primary);
    padding: 0.125rem 0.375rem;
    font-weight: 700;
    font-size: 0.75rem;
    border-radius: 4px;
  }

  .pairing-container {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    font-size: 0.9375rem;
  }

  .player1-name, .player2-name {
    font-weight: 500;
    color: var(--text-primary);
  }

  .txt-winner {
    font-weight: 700;
    color: var(--primary);
  }

  .vs-txt {
    font-size: 0.75rem;
    color: var(--text-muted);
    font-style: italic;
  }

  .bye-txt-italic {
    font-style: italic;
    color: var(--text-muted);
  }

  .muted-date-cell {
    font-size: 0.8125rem;
    color: var(--text-muted);
    font-variant-numeric: tabular-nums;
  }

  .pagination {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 1rem;
    border-top: 1px solid var(--border-color);
    background-color: var(--bg-card);
    flex-wrap: wrap;
    gap: 1rem;
  }

  .pagination-info {
    font-size: 0.875rem;
    color: var(--text-secondary);
  }

  .pagination-buttons {
    display: flex;
    align-items: center;
    gap: 0.5rem;
  }
</style>
