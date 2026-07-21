<script>
  import { tournaments, players } from '../stores.js';
  import { generateFirstRound, playRound, generateNextRound, getSemiFinalLosers, computeRankings } from '../matchEngine.js';

  export let tournamentId;
  export let onBack;

  $: tournament = $tournaments.find(t => t.id === tournamentId);
  $: availablePlayers = $players.filter(p => !tournament?.playerIds.includes(p.id));

  let selectedPlayerId = '';

  function playerName(id) {
    const p = $players.find(pl => pl.id === id);
    return p ? p.name : (id ? 'Unknown' : 'BYE');
  }

  function addPlayerToTournament() {
    if (!selectedPlayerId || !tournament) return;
    const updated = [...tournament.playerIds, selectedPlayerId];
    tournaments.edit(tournament.id, { playerIds: updated });
    selectedPlayerId = '';
  }

  function removePlayerFromTournament(id) {
    if (!tournament) return;
    tournaments.edit(tournament.id, { playerIds: tournament.playerIds.filter(pid => pid !== id) });
  }

  function startTournament() {
    if (!tournament || tournament.playerIds.length < 2) {
      alert('Add at least 2 players before starting.');
      return;
    }
    const firstRound = generateFirstRound(tournament.playerIds);
    tournaments.edit(tournament.id, { status: 'ongoing', rounds: [firstRound] });
  }

  function playCurrentRound() {
    if (!tournament) return;
    const rounds = [...tournament.rounds];
    const currentIndex = rounds.length - 1;
    rounds[currentIndex] = playRound(rounds[currentIndex]);
    tournaments.edit(tournament.id, { rounds });
  }

  function advanceRound() {
    if (!tournament) return;
    const rounds = [...tournament.rounds];
    const lastRound = rounds[rounds.length - 1];

    if (lastRound.length === 1) {
      // Final just completed. Play the 3rd place match if we have semi-final losers pending.
      if (!tournament.thirdPlaceMatch) {
        const losers = getSemiFinalLosers(rounds);
        if (losers && losers.length === 2) {
          const thirdPlaceMatch = playRound([{ id: 'tp', player1Id: losers[0], player2Id: losers[1], winnerId: null, completed: false }])[0];
          const rankings = computeRankings(rounds, thirdPlaceMatch);
          tournaments.edit(tournament.id, { thirdPlaceMatch, rankings, status: 'completed' });
          return;
        }
      }
      const rankings = computeRankings(rounds, tournament.thirdPlaceMatch);
      tournaments.edit(tournament.id, { rankings, status: 'completed' });
      return;
    }

    const nextRound = generateNextRound(lastRound);
    rounds.push(nextRound);
    tournaments.edit(tournament.id, { rounds });
  }

  $: currentRound = tournament?.rounds?.[tournament.rounds.length - 1];
  $: currentRoundComplete = currentRound?.every(m => m.completed);
</script>

{#if tournament}
  <section class="panel">
    <button class="secondary back" on:click={onBack}>&larr; Back to Tournaments</button>
    <h2>{tournament.name}</h2>
    <p class="meta">{tournament.date} · Status: <strong>{tournament.status}</strong></p>

    {#if tournament.status === 'pending'}
      <div class="subpanel">
        <h3>Add Players</h3>
        <div class="row">
          <select bind:value={selectedPlayerId}>
            <option value="">Select a player…</option>
            {#each availablePlayers as p}
              <option value={p.id}>{p.name}</option>
            {/each}
          </select>
          <button on:click={addPlayerToTournament}>Add</button>
        </div>

        <ul class="player-list">
          {#each tournament.playerIds as pid}
            <li>{playerName(pid)} <button class="danger small" on:click={() => removePlayerFromTournament(pid)}>Remove</button></li>
          {/each}
        </ul>

        <button on:click={startTournament} disabled={tournament.playerIds.length < 2}>
          Start Tournament ({tournament.playerIds.length} players)
        </button>
      </div>
    {/if}

    {#if tournament.status === 'ongoing'}
      <div class="subpanel">
        <h3>Round {tournament.rounds.length}</h3>
        <table>
          <thead><tr><th>Player 1</th><th>Player 2</th><th>Winner</th></tr></thead>
          <tbody>
            {#each currentRound as m}
              <tr>
                <td>{playerName(m.player1Id)}</td>
                <td>{playerName(m.player2Id)}</td>
                <td>{m.completed ? playerName(m.winnerId) : '—'}</td>
              </tr>
            {/each}
          </tbody>
        </table>

        {#if !currentRoundComplete}
          <button on:click={playCurrentRound}>🎲 Play Round (Random Results)</button>
        {:else}
          <button on:click={advanceRound}>
            {currentRound.length === 1 ? 'Finish Tournament' : 'Advance to Next Round'}
          </button>
        {/if}
      </div>
    {/if}

    {#if tournament.status === 'completed' && tournament.rankings}
      <div class="subpanel rankings">
        <h3>🏆 Final Rankings</h3>
        <ol>
          <li class="gold">🥇 1st Place: {playerName(tournament.rankings.first)}</li>
          <li class="silver">🥈 2nd Place: {playerName(tournament.rankings.second)}</li>
          {#if tournament.rankings.third}
            <li class="bronze">🥉 3rd Place: {playerName(tournament.rankings.third)}</li>
          {/if}
        </ol>
      </div>
    {/if}
  </section>
{:else}
  <p>Tournament not found.</p>
{/if}

<style>
  .panel { background: white; border-radius: 12px; padding: 1.5rem; box-shadow: 0 1px 3px rgba(0,0,0,0.08); }
  .back { margin-bottom: 1rem; }
  .meta { color: #666; }
  .subpanel { margin-top: 1.5rem; border-top: 1px solid #eee; padding-top: 1rem; }
  .row { display: flex; gap: 0.5rem; margin-bottom: 1rem; }
  select { padding: 0.5rem; border: 1px solid #ccc; border-radius: 6px; flex: 1; }
  button { padding: 0.5rem 1rem; border: none; border-radius: 6px; background: #2E5395; color: white; cursor: pointer; }
  button.secondary { background: #6c757d; }
  button.danger { background: #c0392b; }
  button.small { padding: 0.2rem 0.5rem; font-size: 0.75rem; margin-left: 0.5rem; }
  button:disabled { opacity: 0.5; cursor: not-allowed; }
  .player-list { list-style: none; padding: 0; margin: 0 0 1rem; }
  .player-list li { padding: 0.3rem 0; }
  table { width: 100%; border-collapse: collapse; margin-bottom: 1rem; }
  th, td { text-align: left; padding: 0.5rem; border-bottom: 1px solid #eee; }
  .rankings ol { list-style: none; padding: 0; font-size: 1.1rem; }
  .rankings li { padding: 0.5rem 0; }
  .gold { color: #b8860b; font-weight: bold; }
  .silver { color: #708090; font-weight: bold; }
  .bronze { color: #8b5a2b; font-weight: bold; }
</style>
