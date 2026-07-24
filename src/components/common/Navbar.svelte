<script>
  import { createEventDispatcher } from 'svelte';

  export let currentPage;

  const dispatch = createEventDispatcher();

  const pages = [
    { name: 'Dashboard', value: 'dashboard' },
    { name: 'Players', value: 'players' },
    { name: 'Tournaments', value: 'tournaments' },
    { name: 'Matches', value: 'matches' },
    { name: 'Rankings', value: 'rankings' }
  ];

  function navigateTo(page) {
    dispatch('navigate', page);
  }
</script>

<nav class="navbar" aria-label="Main navigation">
  <div class="brand">Chess Tournament</div>

  <div class="nav-links">
    {#each pages as page (page.value)}
      <button
        type="button"
        class:active={currentPage === page.value}
        on:click={() => navigateTo(page.value)}
      >
        {page.name}
      </button>
    {/each}
  </div>
</nav>

<style>
  .navbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 16px;
    padding: 16px 24px;
    color: white;
    background: #1e3a8a;
  }

  .brand {
    font-size: 1.1rem;
    font-weight: bold;
  }

  .nav-links {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
  }

  button {
    padding: 8px 10px;
    border: 0;
    border-radius: 4px;
    color: white;
    background: transparent;
    cursor: pointer;
  }

  button:hover,
  button.active {
    background: #2563eb;
  }

  @media (max-width: 650px) {
    .navbar {
      align-items: flex-start;
      flex-direction: column;
    }
  }
</style>
