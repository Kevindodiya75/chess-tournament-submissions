<script>
  export let standings = [];
</script>

<div class="leaderboard-card glass-panel">
  <div class="card-header">
    <h3>📊 Official Tournament Standings</h3>
  </div>

  {#if standings.length === 0}
    <div class="empty-state">No standing data available yet.</div>
  {:else}
    <div class="table-wrapper">
      <table class="standings-table">
        <thead>
          <tr>
            <th>Rank</th>
            <th>Grandmaster / Player</th>
            <th>FIDE ELO</th>
            <th class="text-center">Played</th>
            <th class="text-center">Wins</th>
            <th class="text-center">Draws</th>
            <th class="text-center">Losses</th>
            <th class="text-center">BYEs</th>
            <th class="text-right">Total Points</th>
          </tr>
        </thead>
        <tbody>
          {#each standings as player (player.id)}
            <tr class="standing-row {player.rank <= 3 ? `top-rank rank-${player.rank}` : ''}">
              <td class="rank-col">
                {#if player.rank === 1}
                  <span class="rank-badge gold">🥇 1st</span>
                {:else if player.rank === 2}
                  <span class="rank-badge silver">🥈 2nd</span>
                {:else if player.rank === 3}
                  <span class="rank-badge bronze">🥉 3rd</span>
                {:else}
                  <span class="rank-num">#{player.rank}</span>
                {/if}
              </td>
              <td class="player-col">
                <span class="player-icon">♚</span>
                <strong>{player.name}</strong>
              </td>
              <td class="fide-col">
                {player.fideRating ? `⚡ ${player.fideRating}` : '-'}
              </td>
              <td class="text-center">{player.played}</td>
              <td class="text-center text-success">{player.wins}</td>
              <td class="text-center text-muted">{player.draws}</td>
              <td class="text-center text-danger">{player.losses}</td>
              <td class="text-center text-muted">{player.byes}</td>
              <td class="text-right points-col">
                <span class="pts-pill">{player.points} PTS</span>
              </td>
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
  {/if}
</div>

<style>
  .leaderboard-card {
    border-radius: var(--radius-lg);
    overflow: hidden;
  }
  .card-header {
    background: rgba(10, 15, 26, 0.7);
    padding: 1.2rem 1.5rem;
    border-bottom: 1px solid var(--border-subtle);
  }
  .card-header h3 {
    font-size: 1.2rem;
    background: var(--accent-gold-gradient);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }
  .table-wrapper { overflow-x: auto; }
  .standings-table { width: 100%; border-collapse: collapse; text-align: left; }
  .standings-table th, .standings-table td {
    padding: 1rem 1.25rem;
    border-bottom: 1px solid var(--border-subtle);
    font-size: 0.95rem;
  }
  .standings-table th {
    background: rgba(10, 15, 26, 0.5);
    color: var(--text-tertiary);
    font-size: 0.75rem;
    text-transform: uppercase;
    letter-spacing: 0.08em;
    font-weight: 700;
  }
  .standing-row:hover { background: rgba(255, 255, 255, 0.02); }
  .player-col { display: flex; align-items: center; gap: 0.6rem; font-size: 1rem; }
  .player-icon { color: var(--accent-gold); font-size: 1.1rem; }
  
  .rank-badge {
    display: inline-flex; align-items: center; padding: 0.2rem 0.6rem;
    border-radius: var(--radius-full); font-weight: 800; font-size: 0.8rem;
  }
  .rank-badge.gold { background: rgba(245, 158, 11, 0.2); color: #fbbf24; border: 1px solid rgba(245, 158, 11, 0.4); box-shadow: 0 0 10px rgba(245, 158, 11, 0.2); }
  .rank-badge.silver { background: rgba(148, 163, 184, 0.2); color: #cbd5e1; border: 1px solid rgba(148, 163, 184, 0.4); }
  .rank-badge.bronze { background: rgba(217, 119, 6, 0.2); color: #f59e0b; border: 1px solid rgba(217, 119, 6, 0.4); }
  .rank-num { font-weight: 700; color: var(--text-tertiary); padding-left: 0.5rem; }

  .pts-pill {
    background: var(--accent-gold-gradient);
    color: #090d14;
    padding: 0.35rem 0.8rem;
    border-radius: var(--radius-sm);
    font-weight: 900;
    font-size: 0.9rem;
    box-shadow: 0 4px 12px rgba(245, 158, 11, 0.25);
  }
  .text-center { text-align: center; }
  .text-right { text-align: right; }
  .text-success { color: #34d399; font-weight: 700; }
  .text-danger { color: #fb7185; font-weight: 700; }
  .text-muted { color: var(--text-secondary); }
  .fide-col { color: var(--accent-gold); font-size: 0.85rem; font-weight: 600; }
  .top-rank { background: rgba(245, 158, 11, 0.02); }
  .empty-state { padding: 3rem; text-align: center; color: var(--text-secondary); }
</style>
