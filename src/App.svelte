<script>
  import Navbar from './components/common/Navbar.svelte';
  import Dashboard from './pages/Dashboard.svelte';
  import Players from './pages/Players.svelte';
  import Tournaments from './pages/Tournaments.svelte';
  import Matches from './pages/Matches.svelte';
  import Rankings from './pages/Rankings.svelte';

  let currentPage = 'dashboard';

  function handleNavigate(event) {
    currentPage = event.detail;
  }
</script>

<Navbar {currentPage} on:navigate={handleNavigate} />

<main>
  {#if currentPage === 'dashboard'}
    <Dashboard />
  {:else if currentPage === 'players'}
    <Players />
  {:else if currentPage === 'tournaments'}
    <Tournaments />
  {:else if currentPage === 'matches'}
    <Matches />
  {:else if currentPage === 'rankings'}
    <Rankings />
  {/if}
</main>
