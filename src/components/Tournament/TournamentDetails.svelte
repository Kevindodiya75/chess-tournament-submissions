<script>
  import Modal from '../UI/Modal.svelte';
  import Badge from '../UI/Badge.svelte';
  import Icon from '../UI/Icon.svelte';
  import Button from '../UI/Button.svelte';
  import { playerStore } from '../../stores/playerStore.js';
  import { matchStore } from '../../stores/matchStore.js';
  import { routeStore } from '../../stores/routeStore.js';

  // Svelte 5 runes
  let {
    show = $bindable(false),
    tournament = null // Object with derived status
  } = $props();

  // Find detailed player info for registered player IDs
  let registeredPlayers = $derived.by(() => {
    if (!tournament) return [];
    return $playerStore.filter(p => tournament.playerIds.includes(p.id));
  });

  // Find matches generated for this tournament
  let tournamentMatches = $derived.by(() => {
    if (!tournament) return [];
    return $matchStore.filter(m => m.tournamentId === tournament.id);
  });

  // Group matches by round
  let matchesByRound = $derived.by(() => {
    const rounds = {};
    tournamentMatches.forEach(match => {
      if (!rounds[match.round]) {
        rounds[match.round] = [];
      }
      rounds[match.round].push(match);
    });
    return rounds;
  });

  // Get map of player names by ID for rendering match lists
  let playerMap = $derived.by(() => {
    const map = {};
    $playerStore.forEach(p => {
      map[p.id] = p.name;
    });
    return map;
  });

  function getPlayerName(id) {
    if (!id) return 'Bye';
    return playerMap[id] || 'Unknown Player';
  }

  function getStatusVariant(status) {
    switch (status) {
      case 'Upcoming': return 'warning';
      case 'Ongoing': return 'success';
      case 'Completed': return 'neutral';
      default: return 'info';
    }
  }

  function navigateToMatches() {
    show = false;
    routeStore.set('matches');
  }
</script>

<Modal
  bind:show={show}
  title="Tournament Profile & Progress"
  showFooter={false}
>
  {#if tournament}
    <!-- Meta Summary -->
    <div class="details-section shadow-sm">
      <div class="profile-header">
        <h2 class="profile-title">{tournament.name}</h2>
        <Badge variant={getStatusVariant(tournament.status)}>{tournament.status}</Badge>
      </div>

      <div class="profile-grid">
        <div class="profile-item">
          <Icon name="calendar" size={16} />
          <div>
            <div class="item-label">Date</div>
            <div class="item-value">{tournament.date}</div>
          </div>
        </div>

        <div class="profile-item">
          <Icon name="map-pin" size={16} />
          <div>
            <div class="item-label">Location</div>
            <div class="item-value">{tournament.location}</div>
          </div>
        </div>

        <div class="profile-item">
          <Icon name="players" size={16} />
          <div>
            <div class="item-label">Roster Capacity</div>
            <div class="item-value">{registeredPlayers.length} / {tournament.maxPlayers} Registered</div>
          </div>
        </div>
      </div>
    </div>

    <!-- Active tabs / Toggle views -->
    <div class="details-content">
      <div class="sub-section">
        <h4 class="sub-section-title">
          <Icon name="players" size={18} />
          Registered Roster ({registeredPlayers.length})
        </h4>

        {#if registeredPlayers.length === 0}
          <p class="empty-text">No players have been registered yet.</p>
        {:else}
          <div class="roster-table-wrapper">
            <table class="simple-table">
              <thead>
                <tr>
                  <th>Player</th>
                  <th style="text-align: center;">ELO</th>
                  <th>Country</th>
                </tr>
              </thead>
              <tbody>
                {#each registeredPlayers as player (player.id)}
                  <tr>
                    <td><strong>{player.name}</strong></td>
                    <td style="text-align: center;">
                      <span class="rating-txt">{player.rating}</span>
                    </td>
                    <td>{player.country}</td>
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
        {/if}
      </div>

      <div class="sub-section">
        <h4 class="sub-section-title">
          <Icon name="matches" size={18} />
          Tournament Pairings & Matches
        </h4>

        {#if tournamentMatches.length === 0}
          <div class="empty-matches-container">
            <p class="empty-text">No matches have been generated for this tournament.</p>
            {#if tournament.status !== 'Completed' && registeredPlayers.length >= 2}
              <Button size="sm" onclick={navigateToMatches}>
                <Icon name="plus" size={14} />
                Generate Round 1 Pairings
              </Button>
            {/if}
          </div>
        {:else}
          <div class="rounds-vertical-list">
            {#each Object.keys(matchesByRound).sort((a,b) => b-a) as roundKey}
              <div class="round-block">
                <h5 class="round-block-title">Round {roundKey}</h5>
                <div class="round-matches">
                  {#each matchesByRound[roundKey] as match (match.id)}
                    <div class="match-mini-card">
                      <div class="match-players">
                        <span class="p-name {match.winnerId === match.player1Id ? 'p-winner' : ''} {match.winnerId === match.player2Id ? 'p-loser' : ''}">
                          {getPlayerName(match.player1Id)}
                        </span>
                        <span class="vs">vs</span>
                        <span class="p-name {match.winnerId === match.player2Id ? 'p-winner' : ''} {match.winnerId === match.player1Id ? 'p-loser' : ''}">
                          {getPlayerName(match.player2Id)}
                        </span>
                      </div>
                      <div class="match-result-badge">
                        {#if match.winnerId === null}
                          <Badge variant="warning">Pending</Badge>
                        {:else if match.winnerId === 'draw'}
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
              </div>
            {/each}
          </div>
        {/if}
      </div>
    </div>
  {/if}
</Modal>

<style>
  .profile-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 1rem;
    flex-wrap: wrap;
    gap: 0.5rem;
  }

  .profile-title {
    margin: 0;
    font-size: 1.35rem;
    font-weight: 700;
  }

  .profile-grid {
    display: grid;
    grid-template-columns: repeat(1, 1fr);
    gap: 1rem;
  }

  @media (min-width: 480px) {
    .profile-grid {
      grid-template-columns: repeat(3, 1fr);
    }
  }

  .profile-item {
    display: flex;
    align-items: flex-start;
    gap: 0.75rem;
    background-color: var(--bg-card-secondary);
    padding: 0.625rem 0.875rem;
    border-radius: var(--radius-md);
  }

  .profile-item :global(svg) {
    color: var(--primary);
    margin-top: 0.125rem;
  }

  .item-label {
    font-size: 0.75rem;
    color: var(--text-muted);
    font-weight: 500;
  }

  .item-value {
    font-size: 0.875rem;
    font-weight: 600;
    color: var(--text-primary);
  }

  .details-content {
    margin-top: 1.5rem;
    display: flex;
    flex-direction: column;
    gap: 1.75rem;
  }

  .sub-section {
    display: flex;
    flex-direction: column;
    gap: 0.75rem;
  }

  .sub-section-title {
    margin: 0;
    font-size: 1rem;
    font-weight: 600;
    color: var(--text-primary);
    display: flex;
    align-items: center;
    gap: 0.5rem;
    border-bottom: 1px solid var(--border-color);
    padding-bottom: 0.5rem;
  }

  .empty-text {
    font-size: 0.875rem;
    color: var(--text-secondary);
    font-style: italic;
    margin: 0;
  }

  .roster-table-wrapper {
    max-height: 160px;
    overflow-y: auto;
    border: 1px solid var(--border-color);
    border-radius: var(--radius-md);
  }

  .simple-table {
    width: 100%;
    border-collapse: collapse;
    font-size: 0.875rem;
  }

  .simple-table th {
    background-color: var(--bg-card-secondary);
    padding: 0.5rem 0.75rem;
    font-size: 0.75rem;
    font-weight: 600;
    text-transform: uppercase;
    color: var(--text-secondary);
    border-bottom: 1px solid var(--border-color);
    text-align: left;
  }

  .simple-table td {
    padding: 0.5rem 0.75rem;
    border-bottom: 1px solid var(--border-color);
  }

  .simple-table tr:last-child td {
    border-bottom: none;
  }

  .rating-txt {
    background-color: var(--bg-card-secondary);
    padding: 0.125rem 0.375rem;
    border-radius: 4px;
    font-weight: 600;
    font-size: 0.75rem;
  }

  .empty-matches-container {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    gap: 0.75rem;
  }

  .rounds-vertical-list {
    display: flex;
    flex-direction: column;
    gap: 1.25rem;
    max-height: 300px;
    overflow-y: auto;
    padding-right: 0.25rem;
  }

  .round-block {
    display: flex;
    flex-direction: column;
    gap: 0.5rem;
  }

  .round-block-title {
    margin: 0;
    font-size: 0.875rem;
    font-weight: 700;
    color: var(--primary);
    background-color: var(--primary-alpha);
    padding: 0.25rem 0.5rem;
    border-radius: 4px;
    align-self: flex-start;
  }

  .round-matches {
    display: flex;
    flex-direction: column;
    gap: 0.5rem;
  }

  .match-mini-card {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0.625rem 0.875rem;
    border: 1px solid var(--border-color);
    background-color: var(--bg-card);
    border-radius: var(--radius-md);
    gap: 1rem;
  }

  .match-players {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    font-size: 0.875rem;
    flex-grow: 1;
  }

  .p-name {
    font-weight: 500;
  }

  .p-winner {
    color: var(--text-primary);
  }

  .p-loser {
    color: var(--text-secondary);
    opacity: 0.8;
  }

  .vs {
    font-size: 0.75rem;
    color: var(--text-muted);
    font-style: italic;
  }

  .match-result-badge {
    flex-shrink: 0;
  }
</style>
