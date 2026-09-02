<script>
  import { tournamentStore } from '../../stores/tournamentStore.js';

  export let match;
  export let playersMap = new Map();

  $: player1 = playersMap.get(match.player1Id);
  $: player2 = match.player2Id ? playersMap.get(match.player2Id) : null;
  $: isBye = match.winnerId === 'BYE' || !match.player2Id;

  async function handleSelectWinner(winnerId) {
    await tournamentStore.setMatchWinner(match.id, winnerId);
  }

  function simulateSingleMatch() {
    if (!player1 || !player2) return;
    const outcomes = [player1.id, player2.id, 'DRAW'];
    const randomOutcome = outcomes[Math.floor(Math.random() * outcomes.length)];
    handleSelectWinner(randomOutcome);
  }
</script>

<div class="match-card glass-panel {match.status === 'Completed' ? 'completed' : 'pending'}">
  {#if isBye}
    <div class="bye-container">
      <div class="player-pill">
        <span class="p-name">{player1 ? player1.name : 'Unknown Player'}</span>
      </div>
      <span class="badge badge-completed">Assigned Bye (+1 Pt)</span>
    </div>
  {:else}
    <div class="match-row">
      <!-- Player 1 -->
      <div class="player-slot {match.winnerId === player1?.id ? 'winner' : ''}">
        <div class="player-info">
          <span class="player-title">{player1 ? player1.name : 'P1'}</span>
          {#if player1?.fideRating}
            <span class="rating">Rating {player1.fideRating}</span>
          {/if}
        </div>
        {#if match.status === 'Completed'}
          <span class="score-pill {match.score1 === 1 ? 'win' : match.score1 === 0.5 ? 'draw' : 'loss'}">{match.score1}</span>
        {/if}
      </div>

      <div class="vs-badge">VS</div>

      <!-- Player 2 -->
      <div class="player-slot {match.winnerId === player2?.id ? 'winner' : ''}">
        {#if match.status === 'Completed'}
          <span class="score-pill {match.score2 === 1 ? 'win' : match.score2 === 0.5 ? 'draw' : 'loss'}">{match.score2}</span>
        {/if}
        <div class="player-info text-right">
          <span class="player-title">{player2 ? player2.name : 'P2'}</span>
          {#if player2?.fideRating}
            <span class="rating">Rating {player2.fideRating}</span>
          {/if}
        </div>
      </div>
    </div>

    <!-- Match Controls -->
    <div class="match-actions">
      {#if match.status === 'Pending'}
        <div class="action-buttons">
          <button class="btn-outcome" on:click={() => handleSelectWinner(player1.id)}>
            {player1 ? player1.name.split(' ')[0] : 'P1'} Win
          </button>
          <button class="btn-outcome" on:click={() => handleSelectWinner('DRAW')}>
            Draw (½-½)
          </button>
          <button class="btn-outcome" on:click={() => handleSelectWinner(player2.id)}>
            {player2 ? player2.name.split(' ')[0] : 'P2'} Win
          </button>
          <button class="btn-sim" on:click={simulateSingleMatch} title="Simulate Match Randomly">
            Simulate
          </button>
        </div>
      {:else}
        <div class="status-result">
          <span class="result-text">
            {#if match.winnerId === 'DRAW'}
              Draw (0.5 - 0.5)
            {:else if match.winnerId === player1?.id}
              {player1?.name} Won (1 - 0)
            {:else if match.winnerId === player2?.id}
              {player2?.name} Won (1 - 0)
            {/if}
          </span>
          <button class="btn-reset" on:click={() => handleSelectWinner(null)}>
            Edit Result
          </button>
        </div>
      {/if}
    </div>
  {/if}
</div>

<style>
  .match-card {
    padding: 1.1rem 1.25rem;
    display: flex;
    flex-direction: column;
    gap: 0.9rem;
    background: var(--bg-card);
    border: 1px solid var(--border-subtle);
    border-radius: var(--radius-md);
  }
  .match-card.completed {
    border-left: 3px solid var(--accent-emerald);
  }
  .match-card.pending {
    border-left: 3px solid var(--accent-primary);
  }
  .match-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 0.75rem;
  }
  .player-slot {
    display: flex;
    align-items: center;
    gap: 0.6rem;
    flex: 1;
    min-width: 0;
  }
  .player-slot.winner .player-title {
    color: var(--accent-emerald);
    font-weight: 700;
  }
  .player-info {
    display: flex; flex-direction: column; flex: 1; min-width: 0;
  }
  .text-right { text-align: right; }
  .player-title { font-weight: 600; font-size: 0.9rem; color: var(--text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .rating { font-size: 0.75rem; color: var(--text-tertiary); }
  
  .score-pill {
    padding: 0.2rem 0.5rem;
    border-radius: var(--radius-sm);
    font-weight: 700; font-size: 0.8rem;
    flex-shrink: 0;
  }
  .score-pill.win { background: rgba(16, 185, 129, 0.15); color: var(--accent-emerald); }
  .score-pill.draw { background: rgba(245, 158, 11, 0.15); color: var(--accent-gold); }
  .score-pill.loss { background: rgba(244, 63, 94, 0.15); color: var(--accent-rose); }

  .vs-badge {
    font-size: 0.7rem; font-weight: 700;
    color: var(--text-tertiary);
    background: rgba(255, 255, 255, 0.04);
    padding: 0.2rem 0.5rem; border-radius: var(--radius-sm);
    border: 1px solid var(--border-subtle);
    flex-shrink: 0;
  }

  .match-actions {
    border-top: 1px solid var(--border-subtle);
    padding-top: 0.75rem;
  }
  .action-buttons { display: flex; gap: 0.4rem; flex-wrap: wrap; }
  .btn-outcome {
    flex: 1; font-size: 0.75rem; padding: 0.4rem 0.5rem;
    background: rgba(255, 255, 255, 0.04); color: var(--text-primary);
    border: 1px solid var(--border-subtle); white-space: nowrap;
  }
  .btn-outcome:hover {
    background: rgba(255, 255, 255, 0.08); border-color: var(--border-active);
  }
  .btn-sim {
    background: rgba(59, 130, 246, 0.15);
    color: #60a5fa; border: 1px solid rgba(59, 130, 246, 0.3);
    font-size: 0.75rem; padding: 0.4rem 0.6rem;
  }
  .btn-sim:hover { background: rgba(59, 130, 246, 0.25); }

  .status-result {
    display: flex; justify-content: space-between; align-items: center;
    font-size: 0.85rem; color: var(--text-secondary); gap: 0.5rem;
  }
  .result-text { font-weight: 600; color: var(--accent-emerald); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .btn-reset { background: transparent; color: var(--text-tertiary); font-size: 0.75rem; flex-shrink: 0; }
  .btn-reset:hover { color: var(--text-primary); }

  .bye-container { display: flex; justify-content: space-between; align-items: center; width: 100%; }
  .player-pill { display: flex; align-items: center; gap: 0.5rem; }
  .p-name { font-weight: 600; color: var(--text-primary); }
</style>
