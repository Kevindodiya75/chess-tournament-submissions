<script>
  import Navigation from './components/Navigation.svelte';
  import Leaderboard from './components/Leaderboard.svelte';
  import PlayerManager from './components/PlayerManager.svelte';
  import TournamentManager from './components/TournamentManager.svelte';
  import ActiveTournament from './components/ActiveTournament.svelte';

  // Svelte 5 Reactive State
  let activeTab = $state('dashboard');
  let activeTournamentId = $state(null);

  // Automatically reset the active tournament if the user changes tabs
  $effect(() => {
    if (activeTab) {
      activeTournamentId = null;
    }
  });

  function handleSelectTournament(id) {
    activeTournamentId = id;
  }

  function handleBackToTournaments() {
    activeTournamentId = null;
    activeTab = 'tournaments';
  }

  function handleSwitchTab(tab) {
    activeTournamentId = null;
    activeTab = tab;
  }
</script>

<div class="app-layout">
  <!-- Shared navigation header -->
  <Navigation bind:activeTab />

  <!-- Main viewport -->
  <main class="main-content">
    {#if activeTournamentId}
      <ActiveTournament 
        tournamentId={activeTournamentId} 
        onBack={handleBackToTournaments} 
      />
    {:else}
      {#if activeTab === 'dashboard'}
        <Leaderboard 
          onSelectTournament={handleSelectTournament} 
          onSwitchTab={handleSwitchTab} 
        />
      {:else}
        <!-- ... -->
      {/if}

      {#if activeTab === 'players'}
        <PlayerManager />
      {/if}

      {#if activeTab === 'tournaments'}
        <TournamentManager 
          onSelectTournament={handleSelectTournament} 
        />
      {/if}
    {/if}
  </main>
</div>

<style>
  .app-layout {
    display: flex;
    flex-direction: column;
    min-height: 100vh;
  }

  .main-content {
    flex: 1;
    padding-bottom: 60px; /* Space for bottom spacing */
  }
</style>
