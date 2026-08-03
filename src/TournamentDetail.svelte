<script>
  import { onMount } from 'svelte';
  import {
    getTournament,
    getTournamentPlayers,
    getAvailablePlayers,
    addTournamentPlayers,
    removeTournamentPlayer,
    startTournament,
    resetTournament,
    getMatches,
    getRanking
  } from './db.js';

  export let tournament = null;

  let info = tournament;
  let enrolled = [];
  let available = [];
  let selectedIds = [];
  let matches = [];
  let ranking = null;
  let message = '';
  let loading = false;

  $: if (tournament && tournament.id !== info?.id) {
    load(tournament.id);
  }

  onMount(() => {
    if (tournament) load(tournament.id);
  });

  async function load(id) {
    try {
      message = '';
      loading = true;
      info = await getTournament(id);
      enrolled = await getTournamentPlayers(id);
      available = await getAvailablePlayers(id);
      matches = await getMatches(id);
      ranking = await getRanking(id);
      selectedIds = [];
    } catch (err) {
      message = err.message;
    } finally {
      loading = false;
    }
  }

  async function addSelected() {
    if (selectedIds.length === 0) return;
    try {
      await addTournamentPlayers(tournament.id, selectedIds.map((v) => Number(v)));
      await load(tournament.id);
    } catch (err) {
      message = err.message;
    }
  }

  async function removePlayer(playerId) {
    try {
      await removeTournamentPlayer(tournament.id, playerId);
      await load(tournament.id);
    } catch (err) {
      message = err.message;
    }
  }

  async function start() {
    try {
      message = '';
      await startTournament(tournament.id);
      await load(tournament.id);
    } catch (err) {
      message = err.message;
    }
  }

  async function reset() {
    if (!confirm('This will delete all match results for this tournament. Continue?')) return;
    try {
      await resetTournament(tournament.id);
      await load(tournament.id);
    } catch (err) {
      message = err.message;
    }
  }

  $: groupedMatches = matches.reduce((acc, match) => {
    const key = match.round;
    if (!acc[key]) acc[key] = [];
    acc[key].push(match);
    return acc;
  }, {});

  $: sortedRounds = Object.keys(groupedMatches).sort((a, b) => Number(a) - Number(b));

  function labelForRound(round, totalRounds, isLast, hasFinal) {
    if (totalRounds === 1) return 'Final';
    if (round === 1) return 'Round 1';
    if (isLast && hasFinal) return 'Finals';
    return `Round ${round}`;
  }
</script>

<div class="card">
  <h2>{info?.name || 'Tournament'}</h2>
  <p class="meta">
    Date: {info?.date || '-'}
    <span class="status {info?.status}">{info?.status}</span>
    <span class="count">{enrolled.length} player{enrolled.length === 1 ? '' : 's'}</span>
  </p>
  {#if message}<p class="error">{message}</p>{/if}
</div>

<div class="card">
  <h3>Players</h3>
  {#if info?.status === 'pending'}
    {#if available.length > 0}
      <div class="add-players">
        <select multiple bind:value={selectedIds} size="5">
          {#each available as player (player.id)}
            <option value={player.id}>{player.name} (rating {player.rating})</option>
          {/each}
        </select>
        <button class="primary" on:click={addSelected} disabled={selectedIds.length === 0}>
          Add Selected
        </button>
      </div>
    {:else}
      <p>All available players are already enrolled.</p>
    {/if}
  {/if}

  {#if enrolled.length === 0}
    <p>No players enrolled yet.</p>
  {:else}
    <ul class="player-list">
      {#each enrolled as player (player.id)}
        <li>
          <span>{player.name} (rating {player.rating})</span>
          {#if info?.status === 'pending'}
            <button class="danger small" on:click={() => removePlayer(player.id)}>Remove</button>
          {/if}
        </li>
      {/each}
    </ul>
  {/if}

  {#if info?.status === 'pending'}
    <div class="actions">
      <button class="primary" on:click={start} disabled={enrolled.length < 2}>
        Start Tournament
      </button>
      {#if enrolled.length < 2}
        <span class="hint">Add at least 2 players to start.</span>
      {/if}
    </div>
  {/if}
</div>

{#if info?.status === 'completed' && ranking}
  <div class="card podium">
    <h3>Final Rankings</h3>
    <div class="ranks">
      <div class="rank second">
        <div class="place">2nd</div>
        <div class="name">{ranking.runner_up_name || '-'}</div>
      </div>
      <div class="rank first">
        <div class="place">1st</div>
        <div class="name">{ranking.champion_name || '-'}</div>
      </div>
      <div class="rank third">
        <div class="place">3rd</div>
        <div class="name">{ranking.third_place_name || '-'}</div>
      </div>
    </div>
  </div>
{/if}

{#if matches.length > 0}
  <div class="card">
    <h3>Matches</h3>
    {#each sortedRounds as round, i (round)}
      <div class="round">
        <h4>
          {labelForRound(
            Number(round),
            sortedRounds.length,
            i === sortedRounds.length - 1,
            groupedMatches[round].some((m) => m.is_consolation)
          )}
        </h4>
        <ul class="match-list">
          {#each groupedMatches[round] as match (match.id)}
            <li class:consolation={match.is_consolation} class:bye={!match.player2_id}>
              <span class="players">
                {#if match.player2_id}
                  <span class={match.winner_id === match.player1_id ? 'winner' : ''}>
                    {match.player1_name || 'Unknown'}
                  </span>
                  vs
                  <span class={match.winner_id === match.player2_id ? 'winner' : ''}>
                    {match.player2_name || 'Unknown'}
                  </span>
                {:else}
                  <span class="winner">{match.player1_name || 'Unknown'}</span>
                  <span class="bye-label">(bye)</span>
                {/if}
              </span>
              <span class="result">
                Winner: <strong>{match.winner_name || 'Unknown'}</strong>
                {#if match.is_consolation}<em>(3rd place match)</em>{/if}
              </span>
            </li>
          {/each}
        </ul>
      </div>
    {/each}
  </div>
{/if}

{#if info?.status === 'completed'}
  <div class="card">
    <button class="secondary" on:click={reset}>Reset Tournament</button>
  </div>
{/if}

<style>
  .meta {
    display: flex;
    gap: 1rem;
    align-items: center;
    flex-wrap: wrap;
    margin: 0.5rem 0;
  }
  .status {
    text-transform: capitalize;
    font-weight: 600;
    padding: 0.2rem 0.5rem;
    border-radius: 0.25rem;
  }
  .status.pending { background: #ecf0f1; color: #7f8c8d; }
  .status.completed { background: #d5f5e3; color: #27ae60; }
  .count { color: #555; }
  .error { color: #c0392b; }

  .add-players {
    display: flex;
    gap: 0.5rem;
    align-items: flex-start;
    margin-bottom: 1rem;
  }
  select[multiple] {
    min-width: 220px;
  }

  .player-list {
    list-style: none;
    padding: 0;
    margin: 0;
  }
  .player-list li {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 0.5rem;
    border-bottom: 1px solid #e1e4e8;
  }
  .player-list li:last-child { border-bottom: none; }

  .actions {
    margin-top: 1rem;
    display: flex;
    align-items: center;
    gap: 0.75rem;
  }
  .hint { color: #7f8c8d; font-size: 0.85rem; }

  .podium .ranks {
    display: flex;
    align-items: flex-end;
    justify-content: center;
    gap: 1rem;
    margin-top: 1rem;
  }
  .rank {
    flex: 1;
    text-align: center;
    padding: 1rem;
    border-radius: 0.5rem;
    max-width: 180px;
  }
  .first { background: #f1c40f; color: #5a4a00; min-height: 160px; }
  .second { background: #bdc3c7; color: #3d3d3d; min-height: 120px; }
  .third { background: #cd7f32; color: #fff; min-height: 100px; }
  .place { font-size: 1.5rem; font-weight: 700; }
  .name { font-size: 1.1rem; margin-top: 0.5rem; word-break: break-word; }

  .round {
    margin-top: 1.5rem;
  }
  .round h4 {
    margin: 0 0 0.5rem;
    color: #34495e;
    border-bottom: 1px solid #e1e4e8;
    padding-bottom: 0.25rem;
  }
  .match-list {
    list-style: none;
    padding: 0;
    margin: 0;
  }
  .match-list li {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 0.6rem;
    border-bottom: 1px solid #f0f0f0;
  }
  .match-list li.consolation { background: #fef9e7; }
  .match-list li.bye { opacity: 0.85; }
  .winner { font-weight: 700; color: #27ae60; }
  .bye-label { color: #7f8c8d; margin-left: 0.25rem; }
  .result { color: #555; font-size: 0.9rem; }

  button:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }
  button.small {
    padding: 0.3rem 0.6rem;
    font-size: 0.8rem;
  }
</style>
