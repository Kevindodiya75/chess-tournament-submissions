<script>
  import PlayerManager from './lib/components/PlayerManager.svelte';
  import TournamentManager from './lib/components/TournamentManager.svelte';
  import TournamentDetail from './lib/components/TournamentDetail.svelte';

  let view = 'players'; // 'players' | 'tournaments' | 'tournament-detail'
  let activeTournamentId = null;

  function openTournament(id) {
    activeTournamentId = id;
    view = 'tournament-detail';
  }

  function backToTournaments() {
    view = 'tournaments';
    activeTournamentId = null;
  }
</script>

<main>
  <header>
    <h1>♟️ Chess Tournament Management System</h1>
    <nav>
      <button class:active={view === 'players'} on:click={() => (view = 'players')}>Players</button>
      <button class:active={view === 'tournaments' || view === 'tournament-detail'} on:click={() => (view = 'tournaments')}>Tournaments</button>
    </nav>
  </header>

  <div class="content">
    {#if view === 'players'}
      <PlayerManager />
    {:else if view === 'tournaments'}
      <TournamentManager onOpenTournament={openTournament} />
    {:else if view === 'tournament-detail'}
      <TournamentDetail tournamentId={activeTournamentId} onBack={backToTournaments} />
    {/if}
  </div>
</main>

<style>
  :global(body) {
    margin: 0;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
    background: #f4f6f9;
    color: #222;
  }
  main {
    max-width: 900px;
    margin: 0 auto;
    padding: 1.5rem;
  }
  header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 1rem;
    margin-bottom: 1.5rem;
  }
  h1 { font-size: 1.5rem; margin: 0; }
  nav { display: flex; gap: 0.5rem; }
  nav button {
    padding: 0.5rem 1rem;
    border: none;
    border-radius: 6px;
    background: #dde3ea;
    color: #333;
    cursor: pointer;
    font-weight: 600;
  }
  nav button.active {
    background: #2E5395;
    color: white;
  }
</style>
