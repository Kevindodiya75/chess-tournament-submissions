<script>
  import { rankingsStore } from '../../stores/matchStore.js';
  import { playerStore } from '../../stores/playerStore.js';
  import { tournamentStore } from '../../stores/tournamentStore.js';
  import { matchStore } from '../../stores/matchStore.js';
  import { calculateRankings } from '../../utils/ranking.js';
  import Table from '../UI/Table.svelte';
  import EmptyState from '../UI/EmptyState.svelte';

  // Svelte 5 runes
  let {
    tournamentId = ''
  } = $props();

  // Find tournament if filtered
  let selectedTournament = $derived(
    $tournamentStore.find(t => t.id === tournamentId)
  );

  // Compute standings (either global or per-tournament)
  let standings = $derived.by(() => {
    if (!tournamentId) {
      // Use global derived store
      return $rankingsStore;
    } else {
      // Calculate specifically for the tournament
      return calculateRankings(
        $playerStore, 
        $matchStore, 
        tournamentId, 
        selectedTournament?.playerIds || []
      );
    }
  });

  const tableHeaders = [
    { key: 'rank', label: 'Rank', align: 'center', width: '60px' },
    { key: 'name', label: 'Player Name' },
    { key: 'rating', label: 'ELO', align: 'center', width: '80px' },
    { key: 'gp', label: 'GP', align: 'center', width: '60px', title: 'Games Played' },
    { key: 'w', label: 'W', align: 'center', width: '60px', title: 'Wins' },
    { key: 'd', label: 'D', align: 'center', width: '60px', title: 'Draws' },
    { key: 'l', label: 'L', align: 'center', width: '60px', title: 'Losses' },
    { key: 'pts', label: 'Pts', align: 'center', width: '80px', title: 'Points (Win = 1, Draw = 0.5, Bye = 1)' },
    { key: 'win_pct', label: 'Win %', align: 'center', width: '90px' }
  ];
</script>

<div class="ranking-table-container">
  {#if standings.length === 0}
    <EmptyState
      title="No Standings Available"
      description="Pair players and record match results to populate the leaderboard standings."
      icon="rankings"
    />
  {:else}
    <div class="table-card shadow-sm">
      <Table headers={tableHeaders}>
        {#each standings as player, index (player.id)}
          {@const rank = index + 1}
          <tr class={rank <= 3 ? `top-rank-row rank-${rank}` : ''}>
            <td style="text-align: center; font-weight: 700;">
              {#if rank === 1}
                <span class="podium-icon" title="First Place">🥇</span>
              {:else if rank === 2}
                <span class="podium-icon" title="Second Place">🥈</span>
              {:else if rank === 3}
                <span class="podium-icon" title="Third Place">🥉</span>
              {:else}
                <span class="rank-number">{rank}</span>
              {/if}
            </td>
            <td>
              <div class="player-name-cell">
                <span class="p-name">{player.name}</span>
                <span class="p-country">{player.country}</span>
              </div>
            </td>
            <td style="text-align: center;">
              <span class="rating-badge">{player.rating}</span>
            </td>
            <td style="text-align: center; font-variant-numeric: tabular-nums;">
              {player.gamesPlayed}
            </td>
            <td style="text-align: center; color: var(--success); font-weight: 600; font-variant-numeric: tabular-nums;">
              {player.wins}
            </td>
            <td style="text-align: center; color: var(--text-secondary); font-variant-numeric: tabular-nums;">
              {player.draws}
            </td>
            <td style="text-align: center; color: var(--danger); font-variant-numeric: tabular-nums;">
              {player.losses}
            </td>
            <td style="text-align: center; font-weight: 700; font-size: 1rem; color: var(--primary); font-variant-numeric: tabular-nums;">
              {player.points}
            </td>
            <td style="text-align: center;">
              <div class="win-percent-cell">
                <span class="pct-val">{player.winPercentage}%</span>
                <div class="mini-bar">
                  <div class="mini-bar-fill" style="width: {player.winPercentage}%"></div>
                </div>
              </div>
            </td>
          </tr>
        {/each}
      </Table>
    </div>
  {/if}
</div>

<style>
  .table-card {
    background-color: var(--bg-card);
    border-radius: var(--radius-lg);
    overflow: hidden;
  }

  .podium-icon {
    font-size: 1.25rem;
    display: inline-block;
    line-height: 1;
  }

  .rank-number {
    color: var(--text-secondary);
    font-size: 0.875rem;
  }

  .player-name-cell {
    display: flex;
    flex-direction: column;
  }

  .p-name {
    font-weight: 600;
    color: var(--text-primary);
  }

  .p-country {
    font-size: 0.75rem;
    color: var(--text-muted);
  }

  .rating-badge {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
    padding: 0.125rem 0.375rem;
    font-weight: 600;
    border-radius: 4px;
    font-size: 0.8125rem;
  }

  /* Highlight podium finishers */
  .top-rank-row {
    position: relative;
  }

  .rank-1 {
    background-color: rgba(245, 158, 11, 0.02);
  }
  .rank-2 {
    background-color: rgba(148, 163, 184, 0.02);
  }
  .rank-3 {
    background-color: rgba(180, 83, 9, 0.01);
  }

  .win-percent-cell {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 0.25rem;
  }

  .pct-val {
    font-size: 0.8125rem;
    font-weight: 600;
    font-variant-numeric: tabular-nums;
  }

  .mini-bar {
    width: 50px;
    height: 4px;
    background-color: var(--bg-card-secondary);
    border-radius: 2px;
    overflow: hidden;
  }

  .mini-bar-fill {
    height: 100%;
    background-color: var(--primary);
    border-radius: 2px;
  }
</style>
