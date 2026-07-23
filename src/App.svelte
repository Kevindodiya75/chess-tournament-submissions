<script>
  import Navbar from './components/Navbar/Navbar.svelte';
  import ToastContainer from './components/UI/ToastContainer.svelte';
  
  // Route pages
  import Dashboard from './routes/Dashboard.svelte';
  import Players from './routes/Players.svelte';
  import Tournaments from './routes/Tournaments.svelte';
  import Matches from './routes/Matches.svelte';
  import Rankings from './routes/Rankings.svelte';
  
  import { routeStore } from './stores/routeStore.js';
</script>

<div class="app-layout">
  <!-- Navigation Sidebar (Adapts to Mobile Header) -->
  <Navbar />

  <!-- Main View Container -->
  <main class="main-content">
    {#if $routeStore === 'dashboard'}
      <Dashboard />
    {:else if $routeStore === 'players'}
      <Players />
    {:else if $routeStore === 'tournaments'}
      <Tournaments />
    {:else if $routeStore === 'matches'}
      <Matches />
    {:else if $routeStore === 'rankings'}
      <Rankings />
    {/if}
  </main>

  <!-- Global Toast Alert Overlays -->
  <ToastContainer />
</div>
