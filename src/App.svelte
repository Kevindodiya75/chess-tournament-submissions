<script>
  import { onMount } from 'svelte';

  const STORAGE_KEY = 'chess-tournament-data-v1';

  let players = [];
  let tournaments = [];
  let playerForm = { id: '', name: '', rating: 1200, club: '' };
  let tournamentForm = { id: '', name: '', venue: '', rounds: 1 };
  let selectedTournamentId = '';
  let matchLog = [];
  let isReady = false;

  const defaultPlayers = [
    { id: 'P1', name: 'Alice Johnson', rating: 1800, club: 'Lakeside' },
    { id: 'P2', name: 'Ben Carter', rating: 1720, club: 'Central' },
    { id: 'P3', name: 'Chloe Martin', rating: 1660, club: 'North Star' },
    { id: 'P4', name: 'Daniel Lee', rating: 1580, club: 'Summit' },
    { id: 'P5', name: 'Eva Patel', rating: 1500, club: 'Castle' },
    { id: 'P6', name: 'Frank Moore', rating: 1420, club: 'River' }
  ];

  const defaultTournaments = [
    { id: 'T1', name: 'Spring Open', venue: 'City Arena', rounds: 2 },
    { id: 'T2', name: 'Rapid Masters', venue: 'Harbor Hall', rounds: 3 }
  ];

  function generateId(prefix) {
    return `${prefix}-${Math.random().toString(36).slice(2, 9)}`;
  }

  function sortPlayersByRating(list) {
    return [...list].sort((a, b) => b.rating - a.rating);
  }

  function loadState() {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) {
      players = defaultPlayers;
      tournaments = defaultTournaments;
      if (tournaments[0]) selectedTournamentId = tournaments[0].id;
      return;
    }

    try {
      const parsed = JSON.parse(raw);
      players = parsed.players || defaultPlayers;
      tournaments = parsed.tournaments || defaultTournaments;
      matchLog = parsed.matchLog || [];
      selectedTournamentId = parsed.selectedTournamentId || (tournaments[0]?.id || '');
    } catch {
      players = defaultPlayers;
      tournaments = defaultTournaments;
      selectedTournamentId = tournaments[0]?.id || '';
    }
  }

  function saveState() {
    if (!isReady) return;
    localStorage.setItem(
      STORAGE_KEY,
      JSON.stringify({ players, tournaments, matchLog, selectedTournamentId })
    );
  }

  function resetToSample() {
    players = defaultPlayers;
    tournaments = defaultTournaments;
    selectedTournamentId = tournaments[0]?.id || '';
    matchLog = [];
    saveState();
  }

  function addPlayer() {
    if (!playerForm.name.trim()) return;
    const record = {
      id: playerForm.id || generateId('P'),
      name: playerForm.name.trim(),
      rating: Number(playerForm.rating) || 1200,
      club: playerForm.club.trim() || 'Unassigned'
    };
    players = [...players, record];
    playerForm = { id: '', name: '', rating: 1200, club: '' };
    saveState();
  }

  function editPlayer(id) {
    const player = players.find((item) => item.id === id);
    if (!player) return;
    playerForm = { ...player };
    players = players.filter((item) => item.id !== id);
    saveState();
  }

  function deletePlayer(id) {
    players = players.filter((item) => item.id !== id);
    tournaments = tournaments.map((tournament) => ({
      ...tournament,
      players: (tournament.players || []).filter((playerId) => playerId !== id)
    }));
    saveState();
  }

  function addTournament() {
    if (!tournamentForm.name.trim()) return;
    const record = {
      id: tournamentForm.id || generateId('T'),
      name: tournamentForm.name.trim(),
      venue: tournamentForm.venue.trim() || 'TBD',
      rounds: Math.max(1, Number(tournamentForm.rounds) || 1),
      players: []
    };
    tournaments = [...tournaments, record];
    selectedTournamentId = record.id;
    tournamentForm = { id: '', name: '', venue: '', rounds: 1 };
    saveState();
  }

  function editTournament(id) {
    const tournament = tournaments.find((item) => item.id === id);
    if (!tournament) return;
    tournamentForm = { id: tournament.id, name: tournament.name, venue: tournament.venue, rounds: tournament.rounds };
    tournaments = tournaments.filter((item) => item.id !== id);
    selectedTournamentId = tournaments[0]?.id || '';
    saveState();
  }

  function deleteTournament(id) {
    tournaments = tournaments.filter((item) => item.id !== id);
    if (selectedTournamentId === id) {
      selectedTournamentId = tournaments[0]?.id || '';
    }
    saveState();
  }

  function addPlayerToTournament(tournamentId, playerId) {
    const tournament = tournaments.find((item) => item.id === tournamentId);
    if (!tournament || (tournament.players || []).includes(playerId)) return;
    tournament.players = [...(tournament.players || []), playerId];
    tournaments = [...tournaments];
    saveState();
  }

  function removePlayerFromTournament(tournamentId, playerId) {
    const tournament = tournaments.find((item) => item.id === tournamentId);
    if (!tournament) return;
    tournament.players = (tournament.players || []).filter((id) => id !== playerId);
    tournaments = [...tournaments];
    saveState();
  }

  function randomInt(max) {
    return Math.floor(Math.random() * max);
  }

  function generateRandomMatchResult(p1, p2) {
    const firstScore = Math.random();
    const secondScore = Math.random();
    const winner = firstScore >= secondScore ? p1 : p2;
    return {
      player1: p1,
      player2: p2,
      winner,
      score: `${Math.round(firstScore * 10) + 1}-${Math.round(secondScore * 10) + 1}`
    };
  }

  function runRandomTournament() {
    const tournament = tournaments.find((item) => item.id === selectedTournamentId);
    if (!tournament || !tournament.players || tournament.players.length < 2) {
      alert('Add at least two players to the selected tournament before running a random match round.');
      return;
    }

    const roster = [...tournament.players];
    const shuffled = [...roster].sort(() => Math.random() - 0.5);
    const roundMatches = [];

    while (shuffled.length) {
      const p1 = shuffled.shift();
      const p2 = shuffled.shift();
      if (!p2) break;
      const match = generateRandomMatchResult(
        players.find((player) => player.id === p1),
        players.find((player) => player.id === p2)
      );
      roundMatches.push(match);
    }

    matchLog = [
      ...roundMatches.map((match) => ({
        id: generateId('M'),
        tournamentId: tournament.id,
        tournamentName: tournament.name,
        ...match
      })),
      ...matchLog
    ];

    saveState();
  }

  function calculateFinalRankings(tournamentId = selectedTournamentId) {
    const wins = {};
    const relevantMatches = tournamentId
      ? matchLog.filter((match) => match.tournamentId === tournamentId)
      : matchLog;

    relevantMatches.forEach((match) => {
      const winnerId = match.winner?.id || match.winner;
      if (!winnerId) return;
      wins[winnerId] = (wins[winnerId] || 0) + 1;
    });

    const rankedPlayers = tournamentId
      ? players.filter((player) => (tournaments.find((item) => item.id === tournamentId)?.players || []).includes(player.id))
      : [...players];

    return rankedPlayers.sort((a, b) => {
      const winDiff = (wins[b.id] || 0) - (wins[a.id] || 0);
      return winDiff !== 0 ? winDiff : (b.rating || 0) - (a.rating || 0);
    }).slice(0, 3);
  }

  function formPlayerName(playerId) {
    return players.find((player) => player.id === playerId)?.name || 'Unknown player';
  }

  function getTournamentPlayers(tournamentId) {
    const tournament = tournaments.find((item) => item.id === tournamentId);
    return (tournament?.players || []).map((playerId) => players.find((player) => player.id === playerId)).filter(Boolean);
  }

  onMount(() => {
    isReady = true;
    loadState();
  });

  $: selectedTournament = tournaments.find((item) => item.id === selectedTournamentId) || tournaments[0];
  $: tournamentPlayerList = selectedTournament ? getTournamentPlayers(selectedTournament.id) : [];
  $: rankings = calculateFinalRankings(selectedTournament?.id || '');
  $: if (isReady) saveState();
</script>

<svelte:head>
  <title>Chess Tournament Manager</title>
</svelte:head>

<div class="app-shell">
  <header class="topbar">
    <div>
      <p class="eyebrow">Bytelogik Assignment</p>
      <h1>Chess Tournament Manager</h1>
    </div>
    <button class="secondary" on:click={resetToSample}>Reset sample data</button>
  </header>

  <main class="grid-layout">
    <section class="panel">
      <h2>Player Management</h2>
      <form class="stack" on:submit|preventDefault={addPlayer}>
        <input bind:value={playerForm.name} placeholder="Player name" />
        <input bind:value={playerForm.club} placeholder="Club" />
        <input type="number" bind:value={playerForm.rating} min="0" max="3000" placeholder="Rating" />
        <button type="submit">{playerForm.id ? 'Update player' : 'Add player'}</button>
      </form>

      <div class="list-box">
        {#if players.length}
          {#each sortPlayersByRating(players) as player (player.id)}
            <div class="list-item">
              <div>
                <strong>{player.name}</strong>
                <div class="meta">{player.club} • Rating {player.rating}</div>
              </div>
              <div class="actions">
                <button class="small" on:click={() => editPlayer(player.id)}>Edit</button>
                <button class="small danger" on:click={() => deletePlayer(player.id)}>Delete</button>
                <button class="small" on:click={() => selectedTournament && addPlayerToTournament(selectedTournament.id, player.id)}>
                  Add to tournament
                </button>
              </div>
            </div>
          {/each}
        {:else}
          <p>No players added yet.</p>
        {/if}
      </div>
    </section>

    <section class="panel">
      <h2>Tournament Management</h2>
      <form class="stack" on:submit|preventDefault={addTournament}>
        <input bind:value={tournamentForm.name} placeholder="Tournament name" />
        <input bind:value={tournamentForm.venue} placeholder="Venue" />
        <input type="number" bind:value={tournamentForm.rounds} min="1" max="20" placeholder="Rounds" />
        <button type="submit">{tournamentForm.id ? 'Update tournament' : 'Create tournament'}</button>
      </form>

      <div class="list-box">
        {#if tournaments.length}
          {#each tournaments as tournament (tournament.id)}
            <div class="list-item tournament-card">
              <div>
                <strong>{tournament.name}</strong>
                <div class="meta">{tournament.venue} • {tournament.rounds} round(s)</div>
              </div>
              <div class="actions compact">
                <button class="small" on:click={() => (selectedTournamentId = tournament.id)}>Select</button>
                <button class="small" on:click={() => editTournament(tournament.id)}>Edit</button>
                <button class="small danger" on:click={() => deleteTournament(tournament.id)}>Delete</button>
              </div>
            </div>
          {/each}
        {:else}
          <p>No tournaments created yet.</p>
        {/if}
      </div>
    </section>

    <section class="panel wide">
      <div class="section-head">
        <h2>Selected Tournament</h2>
        {#if selectedTournament}
          <button class="primary" on:click={runRandomTournament}>Run random match</button>
        {/if}
      </div>

      {#if selectedTournament}
        <div class="selected-tournament">
          <h3>{selectedTournament.name}</h3>
          <p>{selectedTournament.venue} • {selectedTournament.rounds} rounds</p>
        </div>

        <div class="player-assignment">
          <div>
            <h4>Registered players</h4>
            {#if tournamentPlayerList.length}
              {#each tournamentPlayerList as player (player.id)}
                <div class="slot-item">
                  <span>{player.name}</span>
                  <button class="small danger" on:click={() => removePlayerFromTournament(selectedTournament.id, player.id)}>Remove</button>
                </div>
              {/each}
            {:else}
              <p>No players enrolled yet.</p>
            {/if}
          </div>

          <div>
            <h4>Available players</h4>
            {#if players.length}
              {#each players as player (player.id)}
                {#if !(selectedTournament.players || []).includes(player.id)}
                  <div class="slot-item">
                    <span>{player.name}</span>
                    <button class="small" on:click={() => addPlayerToTournament(selectedTournament.id, player.id)}>Add</button>
                  </div>
                {/if}
              {/each}
            {:else}
              <p>Add players first.</p>
            {/if}
          </div>
        </div>
      {:else}
        <p>Select or create a tournament to manage paired players.</p>
      {/if}
    </section>

    <section class="panel wide">
      <h2>Match System</h2>
      {#if matchLog.length}
        <div class="match-log">
          {#each matchLog as match (match.id)}
            <div class="match-item">
              <strong>{match.tournamentName}</strong>
              <span>{match.player1.name} vs {match.player2.name}</span>
              <span>Winner: {match.winner.name}</span>
              <span>Score: {match.score}</span>
            </div>
          {/each}
        </div>
      {:else}
        <p>No match results recorded yet.</p>
      {/if}
    </section>

    <section class="panel wide">
      <h2>Final Rankings</h2>
      {#if rankings.length}
        <ol class="rankings">
          {#each rankings as player, index (player.id)}
            <li>
              <span>#{index + 1}</span>
              <strong>{player.name}</strong>
              <em>{player.rating} rating</em>
            </li>
          {/each}
        </ol>
      {:else}
        <p>Run some matches to build the leaderboard.</p>
      {/if}
    </section>
  </main>
</div>

<style>
  :global(body) {
    margin: 0;
    font-family: 'Segoe UI', sans-serif;
    background:
      radial-gradient(circle at top left, rgba(80, 119, 255, 0.2), transparent 30%),
      linear-gradient(135deg, #0b1d2b 0%, #0c2d2b 45%, #0d243b 100%);
    color: #18212f;
  }

  * {
    box-sizing: border-box;
  }

  .app-shell {
    max-width: 1380px;
    margin: 0 auto;
    padding: 28px 20px 48px;
  }

  .topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 28px;
    gap: 16px;
    background: rgba(10, 34, 41, 0.7);
    border: 1px solid rgba(255, 255, 255, 0.08);
    border-radius: 18px;
    padding: 18px 22px;
    backdrop-filter: blur(18px);
    box-shadow: 0 14px 30px rgba(2, 10, 16, 0.28);
  }

  .eyebrow {
    margin: 0 0 10px;
    color: #8fd3ff;
    font-size: 0.75rem;
    text-transform: uppercase;
    letter-spacing: 0.12em;
    font-weight: 800;
  }

  h1, h2, h3, h4, p { margin-top: 0; }

  h1 {
    margin-bottom: 0;
    font-size: clamp(2.2rem, 3.3vw, 4rem);
    font-weight: 800;
    letter-spacing: -0.05em;
    color: #eef7ff;
  }

  .grid-layout {
    display: grid;
    grid-template-columns: repeat(2, minmax(280px, 1fr));
    gap: 22px;
  }

  .panel {
    background: rgba(245, 249, 255, 0.92);
    border: 1px solid rgba(135, 154, 198, 0.18);
    border-radius: 26px;
    box-shadow: 0 20px 40px rgba(8, 17, 31, 0.18);
    padding: 22px 22px 18px;
    backdrop-filter: blur(12px);
    transition: transform 0.2s ease, box-shadow 0.2s ease;
  }

  .panel:hover {
    transform: translateY(-2px);
    box-shadow: 0 24px 48px rgba(8, 17, 31, 0.22);
  }

  .wide {
    grid-column: 1 / -1;
  }

  .stack {
    display: grid;
    gap: 12px;
    margin-bottom: 18px;
  }

  input {
    width: 100%;
    border: 1px solid #dce5f3;
    border-radius: 12px;
    padding: 13px 14px;
    font-size: 1rem;
    background: rgba(255, 255, 255, 0.84);
    color: #1d2a3e;
    box-shadow: inset 0 1px 2px rgba(148, 160, 180, 0.08);
    transition: border-color 0.2s ease, box-shadow 0.2s ease;
  }

  input:focus {
    outline: none;
    border-color: #3d6ef3;
    box-shadow: 0 0 0 4px rgba(61, 110, 243, 0.12);
  }

  button {
    appearance: none;
    border: none;
    border-radius: 12px;
    padding: 12px 16px;
    background: linear-gradient(135deg, #1d4de7, #356ef5);
    color: white;
    font-weight: 700;
    cursor: pointer;
    transition: transform 0.15s ease, box-shadow 0.2s ease, opacity 0.2s ease;
    box-shadow: 0 8px 18px rgba(49, 88, 235, 0.22);
  }

  button:hover {
    transform: translateY(-1px);
    filter: brightness(1.05);
  }

  button:active {
    transform: translateY(0);
  }

  button.secondary {
    background: linear-gradient(135deg, #edf3ff, #e0ebff);
    color: #1b2d4f;
    box-shadow: none;
    border: 1px solid rgba(92, 114, 181, 0.12);
  }

  button.primary {
    background: linear-gradient(135deg, #244fe6, #4ea4ff);
  }

  button.small {
    padding: 7px 10px;
    font-size: 0.8rem;
    border-radius: 9px;
    box-shadow: none;
    min-width: 76px;
  }

  button.danger {
    background: linear-gradient(135deg, #f05656, #df3a3a);
  }

  .list-box {
    display: grid;
    gap: 12px;
    max-height: 440px;
    overflow: auto;
    padding-right: 4px;
  }

  .list-item {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 12px;
    background: linear-gradient(180deg, rgba(250, 252, 255, 0.95), rgba(242, 246, 255, 1));
    border: 1px solid #e3eaf7;
    border-radius: 16px;
    padding: 14px 16px;
    box-shadow: 0 6px 14px rgba(98, 115, 179, 0.06);
  }

  .meta {
    color: #59708e;
    font-size: 0.83rem;
    margin-top: 5px;
  }

  .actions {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
    justify-content: flex-end;
  }

  .section-head {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 12px;
    margin-bottom: 12px;
  }

  .selected-tournament {
    margin-bottom: 18px;
    background: linear-gradient(135deg, rgba(43, 74, 180, 0.05), rgba(74, 145, 255, 0.08));
    border: 1px solid rgba(79, 112, 224, 0.08);
    border-radius: 16px;
    padding: 14px 16px;
  }

  .player-assignment {
    display: grid;
    grid-template-columns: repeat(2, minmax(220px, 1fr));
    gap: 18px;
  }

  .slot-item {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 8px;
    background: linear-gradient(180deg, rgba(249, 251, 255, 0.98), rgba(243, 247, 255, 1));
    border: 1px solid #e7edfb;
    padding: 10px 12px;
    border-radius: 12px;
    margin-top: 10px;
  }

  .match-log {
    display: grid;
    gap: 10px;
  }

  .match-item {
    display: grid;
    gap: 4px;
    background: linear-gradient(180deg, rgba(249, 251, 255, 1), rgba(240, 245, 255, 1));
    border-radius: 14px;
    border: 1px solid #e4edff;
    padding: 12px 14px;
  }

  .rankings {
    list-style: none;
    padding: 0;
    margin: 0;
    display: grid;
    gap: 12px;
  }

  .rankings li {
    display: flex;
    align-items: center;
    gap: 14px;
    background: linear-gradient(135deg, #f7faff, #edf4ff);
    border: 1px solid #dfeaff;
    border-radius: 14px;
    padding: 14px 16px;
    box-shadow: 0 8px 20px rgba(92, 113, 178, 0.06);
  }

  .rankings li span {
    min-width: 46px;
    display: inline-block;
    font-weight: 800;
    color: #2c5bff;
    font-size: 0.95rem;
  }

  @media (max-width: 840px) {
    .grid-layout, .player-assignment {
      grid-template-columns: 1fr;
    }

    .topbar, .section-head, .list-item {
      flex-direction: column;
      align-items: flex-start;
    }

    .topbar {
      padding: 16px 18px;
    }
  }
</style>
