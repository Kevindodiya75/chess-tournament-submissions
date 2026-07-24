<script>
  import { tournaments, updateTournament } from '../../stores/tournamentStore.js';
  import PlayerSelector from '../tournaments/PlayerSelector.svelte';
  import { addMatch } from '../../stores/matchStore.js';

  let selectedTournamentId = '';

  $: selectedTournament = $tournaments.find(function (tournament) {
    return tournament.id === Number(selectedTournamentId);
  });

  $: registeredPlayerCount = selectedTournament?.players?.length || 0;

  function shufflePlayers(players) {
    const shuffledPlayers = [...players];

    for (let index = shuffledPlayers.length - 1; index > 0; index -= 1) {
      const randomIndex = Math.floor(Math.random() * (index + 1));
      const currentPlayer = shuffledPlayers[index];

      shuffledPlayers[index] = shuffledPlayers[randomIndex];
      shuffledPlayers[randomIndex] = currentPlayer;
    }

    return shuffledPlayers;
  }

  function generateMatches() {
    if (selectedTournamentId === '') {
      alert('Please select a tournament.');
      return;
    }

    const tournamentPlayers = selectedTournament?.players || [];

    if (tournamentPlayers.length < 2) {
      alert('At least two players are required.');
      return;
    }

    const shuffledPlayers = shufflePlayers(tournamentPlayers);

    for (let index = 0; index + 1 < shuffledPlayers.length; index += 2) {
      addMatch({
        tournamentId: selectedTournament.id,
        round: 1,
        player1: shuffledPlayers[index],
        player2: shuffledPlayers[index + 1],
        winner: null,
        status: 'Pending'
      });
    }
  }

  function handleSavePlayers(event) {
    updateTournament(event.detail);
  }
</script>

<section class="match-generator">
  <label for="tournament">Select Tournament</label>
  <select id="tournament" bind:value={selectedTournamentId}>
    <option value="">Choose a tournament</option>
    {#each $tournaments as tournament (tournament.id)}
      <option value={tournament.id}>{tournament.name}</option>
    {/each}
  </select>

  {#if selectedTournament}
    <p class="player-count">Registered Players: {registeredPlayerCount}</p>

    <PlayerSelector tournament={selectedTournament} on:savePlayers={handleSavePlayers} />

    {#if registeredPlayerCount < 2}
      <p class="help-message">Select and save at least two players before generating matches.</p>
    {/if}
  {/if}

  <button
    type="button"
    disabled={selectedTournament && registeredPlayerCount < 2}
    on:click={generateMatches}
  >
    Generate Matches
  </button>
</section>

<style>
  .match-generator {
    display: flex;
    flex-direction: column;
    gap: 10px;
    max-width: 420px;
    padding: 20px;
    border: 1px solid #d1d5db;
    border-radius: 8px;
    background: white;
  }

  select,
  button {
    padding: 9px;
    border-radius: 4px;
  }

  select {
    border: 1px solid #9ca3af;
  }

  button {
    border: 0;
    color: white;
    background: #2563eb;
    cursor: pointer;
  }

  button:disabled {
    background: #94a3b8;
    cursor: not-allowed;
  }

  .player-count {
    margin: 0;
    font-weight: bold;
  }

  .help-message {
    margin: 0;
    color: #b45309;
  }
</style>
