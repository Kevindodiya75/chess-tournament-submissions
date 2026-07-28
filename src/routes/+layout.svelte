<script>
  import '../app.css';
  import { page } from '$app/state';

  let { children } = $props();

  const navItems = [
    { href: '/', label: 'Dashboard', icon: '🏠' },
    { href: '/players', label: 'Players', icon: '♟️' },
    { href: '/tournaments', label: 'Tournaments', icon: '🏆' }
  ];
</script>

<nav class="navbar">
  <div class="container">
    <a href="/" class="navbar-brand">
      <span class="icon">♚</span>
      <span>ChessMaster</span>
    </a>
    <ul class="nav-links">
      {#each navItems as item}
        <li>
          <a
            href={item.href}
            class:active={page.url.pathname === item.href || (item.href !== '/' && page.url.pathname.startsWith(item.href))}
          >
            <span>{item.icon}</span>
            {item.label}
          </a>
        </li>
      {/each}
    </ul>
  </div>
</nav>

<main>
  <div class="container">
    {@render children()}
  </div>
</main>

<style>
  main {
    min-height: calc(100vh - 70px);
    padding-bottom: 3rem;
  }
</style>
