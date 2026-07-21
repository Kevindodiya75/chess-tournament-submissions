<script>
  import { onMount } from 'svelte'
  import { buildMatches, computeRankings, createPlayer, createTournament } from './lib/chessLogic'

  const storageKey = 'chess-tournament-app'

  let players = []
  let tournaments = []
  let activeTab = 'dashboard'
  let playerForm = { id: '', name: '', rating: '', country: '' }
  let tournamentForm = { id: '', name: '', format: 'Swiss' }
  let selectedTournamentId = ''
  let tournamentPlayerIds = []
  let matchResults = []
  let matchSummary = []

  onMount(() => {
    const saved = localStorage.getItem(storageKey)
    if (saved) {
      const parsed = JSON.parse(saved)
      players = parsed.players || []
      tournaments = parsed.tournaments || []
      matchResults = parsed.matchResults || []
      selectedTournamentId = tournaments[0]?.id || ''
      tournamentPlayerIds = tournaments[0]?.players || []
      matchSummary = buildSummary()
    } else {
      players = [
        createPlayer('p1', 'Rahul', 1800, 'India'),
        createPlayer('p2', 'Arjun', 1750, 'India'),
        createPlayer('p3', 'Priya', 1820, 'India'),
        createPlayer('p4', 'Akash', 1710, 'India')
      ]
      tournaments = [createTournament('t1', 'Weekend Open', 'Swiss', ['p1', 'p2', 'p3', 'p4'])]
      selectedTournamentId = 't1'
      tournamentPlayerIds = ['p1', 'p2', 'p3', 'p4']
      saveState()
    }
  })

  function saveState() {
    localStorage.setItem(storageKey, JSON.stringify({ players, tournaments, matchResults }))
    matchSummary = buildSummary()
  }

  function resetPlayerForm() {
    playerForm = { id: '', name: '', rating: '', country: '' }
  }

  function resetTournamentForm() {
    tournamentForm = { id: '', name: '', format: 'Swiss' }
    tournamentPlayerIds = []
  }

  function addPlayer() {
    if (!playerForm.name.trim()) return
    const newPlayer = createPlayer(
      playerForm.id || crypto.randomUUID(),
      playerForm.name,
      playerForm.rating,
      playerForm.country
    )
    players = [...players, newPlayer]
    saveState()
    resetPlayerForm()
  }

  function updatePlayer(id) {
    players = players.map((player) => (player.id === id ? { ...player, id, name: playerForm.name.trim(), rating: Number(playerForm.rating) || 0, country: playerForm.country.trim() || 'Unknown' } : player))
    saveState()
    resetPlayerForm()
  }

  function editPlayer(player) {
    playerForm = { id: player.id, name: player.name, rating: player.rating, country: player.country }
  }

  function deletePlayer(id) {
    players = players.filter((player) => player.id !== id)
    tournaments = tournaments.map((tournament) => ({
      ...tournament,
      players: tournament.players.filter((playerId) => playerId !== id)
    }))
    saveState()
  }

  function addTournament() {
    if (!tournamentForm.name.trim()) return
    const newTournament = createTournament(
      tournamentForm.id || crypto.randomUUID(),
      tournamentForm.name,
      tournamentForm.format,
      tournamentPlayerIds
    )
    tournaments = [...tournaments, newTournament]
    selectedTournamentId = newTournament.id
    saveState()
    resetTournamentForm()
  }

  function updateTournament(id) {
    tournaments = tournaments.map((tournament) => (tournament.id === id ? { ...tournament, name: tournamentForm.name.trim(), format: tournamentForm.format, players: tournamentPlayerIds } : tournament))
    saveState()
    resetTournamentForm()
  }

  function editTournament(tournament) {
    tournamentForm = { id: tournament.id, name: tournament.name, format: tournament.format }
    tournamentPlayerIds = [...tournament.players]
    selectedTournamentId = tournament.id
  }

  function deleteTournament(id) {
    tournaments = tournaments.filter((tournament) => tournament.id !== id)
    if (selectedTournamentId === id) {
      selectedTournamentId = tournaments[0]?.id || ''
      tournamentPlayerIds = tournaments[0]?.players || []
    }
    saveState()
  }

  function toggleTournamentPlayer(playerId) {
    tournamentPlayerIds = tournamentPlayerIds.includes(playerId)
      ? tournamentPlayerIds.filter((id) => id !== playerId)
      : [...tournamentPlayerIds, playerId]
  }

  function generateMatches() {
    const tournament = tournaments.find((item) => item.id === selectedTournamentId)
    if (!tournament || tournament.players.length < 2) return
    const matches = buildMatches(tournament.players)
    matchResults = [
      ...matchResults,
      {
        id: crypto.randomUUID(),
        tournamentId: tournament.id,
        createdAt: new Date().toISOString(),
        matches
      }
    ]
    saveState()
  }

  function buildSummary() {
    const rankedPlayers = computeRankings(players, matchResults.flatMap((entry) => entry.matches))
    return rankedPlayers.slice(0, 3)
  }

  function setActiveTab(tab) {
    activeTab = tab
  }
</script>

<svelte:head>
  <title>Chess Tournament Manager</title>
</svelte:head>

<div class="app-shell">
  <aside class="sidebar">
    <h1>♟️ Chess Hub</h1>
    <nav>
      <button class:active={activeTab === 'dashboard'} on:click={() => setActiveTab('dashboard')}>Dashboard</button>
      <button class:active={activeTab === 'players'} on:click={() => setActiveTab('players')}>Players</button>
      <button class:active={activeTab === 'tournaments'} on:click={() => setActiveTab('tournaments')}>Tournaments</button>
      <button class:active={activeTab === 'matches'} on:click={() => setActiveTab('matches')}>Matches</button>
      <button class:active={activeTab === 'rankings'} on:click={() => setActiveTab('rankings')}>Rankings</button>
    </nav>
  </aside>

  <main class="content">
    {#if activeTab === 'dashboard'}
      <section class="card">
        <h2>Dashboard</h2>
        <p>Manage players, tournaments, and results from a single place.</p>
        <div class="stats-grid">
          <div class="stat">
            <strong>{players.length}</strong>
            <span>Players</span>
          </div>
          <div class="stat">
            <strong>{tournaments.length}</strong>
            <span>Tournaments</span>
          </div>
          <div class="stat">
            <strong>{matchResults.length}</strong>
            <span>Match rounds</span>
          </div>
        </div>
      </section>
    {/if}

    {#if activeTab === 'players'}
      <section class="card">
        <h2>Players</h2>
        <form on:submit|preventDefault={playerForm.id ? () => updatePlayer(playerForm.id) : addPlayer}>
          <input bind:value={playerForm.name} placeholder="Player name" />
          <input bind:value={playerForm.rating} type="number" placeholder="Rating" />
          <input bind:value={playerForm.country} placeholder="Country" />
          <button type="submit">{playerForm.id ? 'Update player' : 'Add player'}</button>
        </form>
        <ul class="list">
          {#each players as player}
            <li>
              <span>{player.name} · {player.country} · rating {player.rating}</span>
              <div>
                <button on:click={() => editPlayer(player)}>Edit</button>
                <button on:click={() => deletePlayer(player.id)}>Delete</button>
              </div>
            </li>
          {/each}
        </ul>
      </section>
    {/if}

    {#if activeTab === 'tournaments'}
      <section class="card">
        <h2>Tournaments</h2>
        <form on:submit|preventDefault={tournamentForm.id ? () => updateTournament(tournamentForm.id) : addTournament}>
          <input bind:value={tournamentForm.name} placeholder="Tournament name" />
          <select bind:value={tournamentForm.format}>
            <option value="Swiss">Swiss</option>
            <option value="Knockout">Knockout</option>
          </select>
          <button type="submit">{tournamentForm.id ? 'Update tournament' : 'Create tournament'}</button>
        </form>
        <div class="chip-row">
          {#each tournaments as tournament}
            <button class="chip" on:click={() => editTournament(tournament)}>{tournament.name}</button>
          {/each}
        </div>
        <div class="player-select">
          {#each players as player}
            <label>
              <input type="checkbox" checked={tournamentPlayerIds.includes(player.id)} on:change={() => toggleTournamentPlayer(player.id)} />
              {player.name}
            </label>
          {/each}
        </div>
        <ul class="list">
          {#each tournaments as tournament}
            <li>
              <span>{tournament.name} · {tournament.format} · {tournament.players.length} players</span>
              <div>
                <button on:click={() => editTournament(tournament)}>Edit</button>
                <button on:click={() => deleteTournament(tournament.id)}>Delete</button>
              </div>
            </li>
          {/each}
        </ul>
      </section>
    {/if}

    {#if activeTab === 'matches'}
      <section class="card">
        <h2>Matches</h2>
        <select bind:value={selectedTournamentId}>
          {#each tournaments as tournament}
            <option value={tournament.id}>{tournament.name}</option>
          {/each}
        </select>
        <button on:click={generateMatches}>Generate matches</button>
        {#each matchResults as result}
          <div class="match-card">
            <strong>{result.createdAt.slice(0, 10)}</strong>
            <ul>
              {#each result.matches as match}
                <li>{match.playerA} vs {match.playerB} · winner {match.winner}</li>
              {/each}
            </ul>
          </div>
        {/each}
      </section>
    {/if}

    {#if activeTab === 'rankings'}
      <section class="card">
        <h2>Rankings</h2>
        <ol class="podium">
          {#each matchSummary as player, index}
            <li class:gold={index === 0} class:silver={index === 1} class:bronze={index === 2}>
              {index === 0 ? '🥇' : index === 1 ? '🥈' : '🥉'} {player.name} · {player.wins} wins
            </li>
          {/each}
        </ol>
      </section>
    {/if}
  </main>
</div>

<style>
  :global(body) {
    margin: 0;
    font-family: Arial, sans-serif;
    background: #0f172a;
    color: #e2e8f0;
  }

  .app-shell {
    display: grid;
    grid-template-columns: 260px 1fr;
    min-height: 100vh;
  }

  .sidebar {
    background: #111827;
    padding: 1.5rem;
  }

  .sidebar nav {
    display: flex;
    flex-direction: column;
    gap: 0.75rem;
    margin-top: 1rem;
  }

  .sidebar button,
  .card button,
  .list button,
  .chip {
    border: none;
    border-radius: 999px;
    padding: 0.65rem 0.9rem;
    cursor: pointer;
    background: #1f2937;
    color: #f8fafc;
  }

  .sidebar button.active {
    background: #f59e0b;
    color: #111827;
  }

  .content {
    padding: 1.5rem;
    display: grid;
    gap: 1rem;
  }

  .card {
    background: #111827;
    border: 1px solid #334155;
    border-radius: 16px;
    padding: 1.25rem;
  }

  .stats-grid {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 0.75rem;
    margin-top: 1rem;
  }

  .stat {
    background: #1f2937;
    border-radius: 12px;
    padding: 1rem;
    display: flex;
    flex-direction: column;
    gap: 0.25rem;
  }

  form {
    display: flex;
    flex-wrap: wrap;
    gap: 0.5rem;
    margin-bottom: 1rem;
  }

  input,
  select {
    border: 1px solid #475569;
    border-radius: 10px;
    padding: 0.65rem 0.75rem;
    background: #020617;
    color: #f8fafc;
  }

  .list {
    list-style: none;
    padding: 0;
    display: grid;
    gap: 0.75rem;
  }

  .list li {
    display: flex;
    justify-content: space-between;
    align-items: center;
    background: #1f2937;
    border-radius: 10px;
    padding: 0.75rem 1rem;
  }

  .chip-row {
    display: flex;
    flex-wrap: wrap;
    gap: 0.5rem;
    margin-bottom: 1rem;
  }

  .player-select {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
    gap: 0.5rem;
    margin-bottom: 1rem;
  }

  .match-card {
    background: #1f2937;
    border-radius: 12px;
    padding: 0.75rem 1rem;
    margin-top: 0.75rem;
  }

  .podium {
    display: grid;
    gap: 0.75rem;
    padding-left: 1rem;
  }

  .gold { color: #fbbf24; }
  .silver { color: #cbd5e1; }
  .bronze { color: #d97706; }
</style>
