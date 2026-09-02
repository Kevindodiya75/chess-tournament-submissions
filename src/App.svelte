<script>
  import { onMount } from 'svelte';
  import Navbar from './components/Navbar.svelte';
  import PlayerList from './components/Players/PlayerList.svelte';
  import TournamentList from './components/Tournaments/TournamentList.svelte';
  import { seedInitialData } from './db/database.js';

  let activeTab = 'tournaments';

  onMount(async () => {
    await seedInitialData();
  });
</script>

<div class="app-layout">
  <Navbar {activeTab} onSelectTab={(tab) => activeTab = tab} />

  <main class="main-content">
    {#if activeTab === 'tournaments'}
      <TournamentList />
    {:else if activeTab === 'players'}
      <PlayerList />
    {/if}
  </main>
</div>

<style>
  .app-layout {
    min-height: 100vh;
    display: flex;
    flex-direction: column;
  }
  .main-content {
    flex: 1;
    max-width: 1200px;
    width: 100%;
    margin: 0 auto;
    padding: 2rem 1.5rem 4rem 1.5rem;
  }
</style>
