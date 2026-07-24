<script>
  import { updateMatch } from '../../stores/matchStore.js';

  export let matches = [];
  let selectedWinners = {};

  function getPlayerName(player) {
    if (player && typeof player === 'object') {
      return player.name;
    }

    return player;
  }

  function getWinnerName(winner) {
    return winner ? getPlayerName(winner) : '-';
  }

  function completeMatch(match) {
    const selectedWinner = selectedWinners[match.id];

    if (!selectedWinner) {
      alert('Please select a winner or draw.');
      return;
    }

    const winner = selectedWinner === 'Draw' ? 'Draw' : selectedWinner;

    updateMatch({
      ...match,
      winner,
      status: 'Completed'
    });
  }
</script>

{#if matches.length === 0}
  <p class="empty-message">No matches available.</p>
{:else}
  <div class="match-list">
    {#each matches as match (match.id)}
      <article class="match-card">
        <h3>{getPlayerName(match.player1)} vs {getPlayerName(match.player2)}</h3>
        <p><strong>Round:</strong> {match.round}</p>
        <p><strong>Status:</strong> {match.status}</p>
        <p><strong>Winner:</strong> {getWinnerName(match.winner)}</p>

        {#if match.status === 'Pending'}
          <div class="result-actions">
            <label for={`winner-${match.id}`}>Winner</label>
            <select id={`winner-${match.id}`} bind:value={selectedWinners[match.id]}>
              <option value="">Choose a result</option>
              <option value={match.player1}>{getPlayerName(match.player1)}</option>
              <option value={match.player2}>{getPlayerName(match.player2)}</option>
              <option value="Draw">Draw</option>
            </select>
            <button type="button" on:click={() => completeMatch(match)}>Complete Match</button>
          </div>
        {/if}
      </article>
    {/each}
  </div>
{/if}

<style>
  .match-list {
    display: grid;
    gap: 16px;
  }

  .match-card {
    padding: 16px;
    border: 1px solid #d1d5db;
    border-radius: 8px;
    background: white;
  }

  h3 {
    margin: 0 0 12px;
  }

  p {
    margin: 8px 0;
  }

  .result-actions {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px;
    margin-top: 16px;
  }

  select,
  button {
    padding: 8px;
    border-radius: 4px;
  }

  select {
    border: 1px solid #9ca3af;
  }

  button {
    border: 0;
    color: white;
    background: #16a34a;
    cursor: pointer;
  }

  .empty-message {
    padding: 16px;
    color: #6b7280;
    text-align: center;
  }
</style>
