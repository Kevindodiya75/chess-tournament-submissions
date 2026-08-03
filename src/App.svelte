<script>
  import { onMount } from 'svelte';
  import { initDB } from './db.js';
  import Players from './Players.svelte';
  import Tournaments from './Tournaments.svelte';
  import TournamentDetail from './TournamentDetail.svelte';

  let ready = false;
  let error = '';
  let activeTab = 'players';
  let selectedTournament = null;

  onMount(async () => {
    try {
      await initDB();
      ready = true;
    } catch (err) {
      error = err.message;
    }
  });

  function showTournament(event) {
    selectedTournament = event.detail;
  }

  function backToTournaments() {
    selectedTournament = null;
    activeTab = 'tournaments';
  }
</script>

<main>
  <h1>Chess Tournament Manager</h1>

  {#if error}
    <p class="error">{error}</p>
  {:else if !ready}
    <p class="loading">Loading database...</p>
  {:else}
    {#if selectedTournament}
      <button class="secondary back" on:click={backToTournaments}>
        ← Back to Tournaments
      </button>
      <TournamentDetail tournament={selectedTournament} />
    {:else}
      <nav class="tabs">
        <button
          class="tab {activeTab === 'players' ? 'active' : ''}"
          on:click={() => (activeTab = 'players')}
        >
          Players
        </button>
        <button
          class="tab {activeTab === 'tournaments' ? 'active' : ''}"
          on:click={() => (activeTab = 'tournaments')}
        >
          Tournaments
        </button>
      </nav>

      {#if activeTab === 'players'}
        <Players />
      {:else}
        <Tournaments on:manage={showTournament} />
      {/if}
    {/if}
  {/if}
</main>

<style>
  main {
    max-width: 960px;
    margin: 0 auto;
    padding: 1rem;
  }
  h1 {
    text-align: center;
    margin-bottom: 1.5rem;
    color: #2c3e50;
  }
  .error {
    color: #c0392b;
    text-align: center;
  }
  .loading {
    text-align: center;
    color: #7f8c8d;
  }
  .tabs {
    display: flex;
    gap: 0.5rem;
    margin-bottom: 1rem;
  }
  .tab {
    background: #ecf0f1;
    color: #2c3e50;
    flex: 1;
    padding: 0.75rem;
    font-weight: 600;
  }
  .tab.active {
    background: #2980b9;
    color: #fff;
  }
  .back {
    margin-bottom: 1rem;
  }
</style>
