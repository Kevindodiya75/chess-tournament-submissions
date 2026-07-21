<script>
  import PlayerManager from './components/PlayerManager.svelte';
  import TournamentManager from './components/TournamentManager.svelte';
  import MatchSystem from './components/MatchSystem.svelte';

  let currentTab = 'players';

  let players = [
    { id: '1', name: 'Magnus Carlsen', rating: 2882 },
    { id: '2', name: 'Hikaru Nakamura', rating: 2875 },
    { id: '3', name: 'Alireza Firouzja', rating: 2805 },
    { id: '4', name: 'Fabiano Caruana', rating: 2804 }
  ];

  let tournaments = [];
  let selectedTournamentId = null;
  let matches = [];

  // Player Actions
  function addPlayer(name, rating) {
    players = [...players, { id: Date.now().toString(), name, rating: Number(rating) }];
  }
  function deletePlayer(id) {
    players = players.filter(p => p.id !== id);
  }

  // Tournament Actions
  function createTournament(name) {
    const newT = { id: Date.now().toString(), name, playerIds: players.map(p => p.id), status: 'Ready' };
    tournaments = [...tournaments, newT];
    selectedTournamentId = newT.id;
    currentTab = 'matches'; // Automatically direct to matches when created
  }

  // Match Actions
  function simulateMatches() {
    const t = tournaments.find(item => item.id === selectedTournamentId);
    if (!t) return;

    const participants = players.filter(p => t.playerIds.includes(p.id));
    const shuffled = [...participants].sort(() => 0.5 - Math.random());
    let newMatches = [];

    for (let i = 0; i < shuffled.length - 1; i += 2) {
      let p1 = shuffled[i];
      let p2 = shuffled[i + 1];
      let winner = Math.random() > 0.5 ? p1 : p2;
      newMatches.push({ id: Date.now() + i, tournamentId: t.id, player1: p1, player2: p2, winnerId: winner.id });
    }

    matches = [...matches.filter(m => m.tournamentId !== t.id), ...newMatches];
    tournaments = tournaments.map(item => item.id === t.id ? { ...item, status: 'Completed' } : item);
  }

  $: selectedTournament = tournaments.find(t => t.id === selectedTournamentId);
</script>

<main class="container">
  <header>
    <h1>♟️ Chess Tournament Management System</h1>
    <nav>
      <button class:active={currentTab === 'players'} on:click={() => currentTab = 'players'}>Players</button>
      <button class:active={currentTab === 'tournaments'} on:click={() => currentTab = 'tournaments'}>Tournaments</button>
      <button class:active={currentTab === 'matches'} on:click={() => currentTab = 'matches'}>Matches & Podium</button>
    </nav>
  </header>

  <div class="content">
    {#if currentTab === 'players'}
      <PlayerManager {players} onAddPlayer={addPlayer} onDeletePlayer={deletePlayer} />
    {:else if currentTab === 'tournaments'}
      <TournamentManager {tournaments} {players} onCreateTournament={createTournament} selectedId={selectedTournamentId} onSelectTournament={(id) => selectedTournamentId = id} />
    {:else if currentTab === 'matches'}
      <MatchSystem {selectedTournament} {players} {matches} onSimulateMatches={simulateMatches} />
    {/if}
  </div>
</main>

<style>
  :global(body) { font-family: 'Inter', system-ui, sans-serif; background: #0f172a; color: #f8fafc; margin: 0; padding: 20px; }
  .container { max-width: 900px; margin: 0 auto; }
  header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #334155; padding-bottom: 15px; margin-bottom: 25px; }
  h1 { font-size: 1.4rem; margin: 0; color: #38bdf8; }
  nav { display: flex; gap: 8px; }
  nav button { background: #1e293b; border: 1px solid #334155; color: #94a3b8; padding: 8px 14px; border-radius: 6px; cursor: pointer; font-weight: 600; }
  nav button.active { background: #2563eb; color: white; border-color: #2563eb; }
</style>