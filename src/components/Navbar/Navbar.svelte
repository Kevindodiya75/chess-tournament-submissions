<script>
  import { routeStore, themeStore, toggleTheme, globalSearchStore } from '../../stores/routeStore.js';
  import Icon from '../UI/Icon.svelte';

  // State to manage mobile menu toggle
  let isMobileMenuOpen = $state(false);

  const navItems = [
    { id: 'dashboard', label: 'Dashboard', icon: 'dashboard' },
    { id: 'players', label: 'Players', icon: 'players' },
    { id: 'tournaments', label: 'Tournaments', icon: 'tournaments' },
    { id: 'matches', label: 'Match Manager', icon: 'matches' },
    { id: 'rankings', label: 'Standings', icon: 'rankings' }
  ];

  function setRoute(routeId) {
    routeStore.set(routeId);
    isMobileMenuOpen = false;
  }

  function toggleMobileMenu() {
    isMobileMenuOpen = !isMobileMenuOpen;
  }
</script>

<!-- Desktop / General Navigation -->
<nav class="sidebar">
  <div class="brand">
    <div class="brand-logo">
      <Icon name="tournaments" size={24} color="var(--primary)" />
    </div>
    <span class="brand-name">ChessArena</span>
  </div>

  <!-- Search input inside Sidebar -->
  <div class="sidebar-search">
    <div class="search-input-wrapper">
      <span class="search-icon"><Icon name="search" size={16} /></span>
      <input 
        type="text" 
        placeholder="Global search..." 
        bind:value={$globalSearchStore}
        class="search-field"
      />
      {#if $globalSearchStore}
        <button class="clear-search-btn" onclick={() => $globalSearchStore = ''}>
          <Icon name="close" size={12} />
        </button>
      {/if}
    </div>
  </div>

  <ul class="nav-links">
    {#each navItems as item}
      <li class="nav-item">
        <button 
          class="nav-link {$routeStore === item.id ? 'active' : ''}" 
          onclick={() => setRoute(item.id)}
        >
          <Icon name={item.icon} size={20} />
          <span>{item.label}</span>
        </button>
      </li>
    {/each}
  </ul>

  <div class="sidebar-footer">
    <button class="theme-toggle" onclick={toggleTheme} aria-label="Toggle visual theme">
      <Icon name={$themeStore === 'light' ? 'moon' : 'sun'} size={20} />
      <span>{$themeStore === 'light' ? 'Dark Mode' : 'Light Mode'}</span>
    </button>
  </div>
</nav>

<!-- Mobile Navigation Header -->
<header class="mobile-header">
  <div class="mobile-header-left">
    <button class="menu-toggle-btn" onclick={toggleMobileMenu} aria-label="Toggle menu">
      <Icon name={isMobileMenuOpen ? 'close' : 'filter'} size={24} />
    </button>
    <div class="mobile-brand">
      <Icon name="tournaments" size={20} color="var(--primary)" />
      <span>ChessArena</span>
    </div>
  </div>

  <button class="mobile-theme-toggle" onclick={toggleTheme} aria-label="Toggle theme">
    <Icon name={$themeStore === 'light' ? 'moon' : 'sun'} size={20} />
  </button>
</header>

{#if isMobileMenuOpen}
  <div class="mobile-menu-overlay" onclick={toggleMobileMenu} role="presentation">
    <!-- svelte-ignore a11y_click_events_have_key_events -->
    <!-- svelte-ignore a11y_no_static_element_interactions -->
    <div class="mobile-menu" onclick={e => e.stopPropagation()}>
      <div class="mobile-search-section">
        <div class="search-input-wrapper">
          <span class="search-icon"><Icon name="search" size={16} /></span>
          <input 
            type="text" 
            placeholder="Search players, tournaments..." 
            bind:value={$globalSearchStore}
            class="search-field"
          />
        </div>
      </div>
      <ul class="mobile-nav-links">
        {#each navItems as item}
          <li>
            <button 
              class="mobile-nav-link {$routeStore === item.id ? 'active' : ''}" 
              onclick={() => setRoute(item.id)}
            >
              <Icon name={item.icon} size={20} />
              <span>{item.label}</span>
            </button>
          </li>
        {/each}
      </ul>
    </div>
  </div>
{/if}

<style>
  /* Sidebar Layout (Desktop) */
  .sidebar {
    width: 260px;
    height: 100vh;
    background-color: var(--bg-card);
    border-right: 1px solid var(--border-color);
    display: flex;
    flex-direction: column;
    padding: 1.5rem 1rem;
    box-sizing: border-box;
    flex-shrink: 0;
  }

  .brand {
    display: flex;
    align-items: center;
    gap: 0.75rem;
    padding: 0.5rem;
    margin-bottom: 1.5rem;
  }

  .brand-logo {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 38px;
    height: 38px;
    border-radius: var(--radius-md);
    background-color: var(--primary-alpha);
  }

  .brand-name {
    font-size: 1.25rem;
    font-weight: 700;
    color: var(--text-primary);
    letter-spacing: -0.02em;
  }

  .sidebar-search {
    margin-bottom: 1.5rem;
    padding: 0 0.5rem;
  }

  .search-input-wrapper {
    position: relative;
    display: flex;
    align-items: center;
    width: 100%;
  }

  .search-icon {
    position: absolute;
    left: 0.75rem;
    color: var(--text-muted);
    display: flex;
    align-items: center;
    pointer-events: none;
  }

  .search-field {
    width: 100%;
    padding: 0.5rem 0.5rem 0.5rem 2.25rem;
    font-family: inherit;
    font-size: 0.875rem;
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
    border: 1px solid transparent;
    border-radius: var(--radius-md);
    transition: all 0.2s;
  }

  .search-field:focus {
    outline: none;
    background-color: var(--bg-card);
    border-color: var(--border-color-hover);
  }

  .clear-search-btn {
    position: absolute;
    right: 0.5rem;
    background: transparent;
    border: none;
    cursor: pointer;
    color: var(--text-muted);
    padding: 0.25rem;
    border-radius: 50%;
    display: flex;
    align-items: center;
  }

  .clear-search-btn:hover {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
  }

  .nav-links {
    list-style: none;
    padding: 0;
    margin: 0;
    display: flex;
    flex-direction: column;
    gap: 0.25rem;
    flex-grow: 1;
  }

  .nav-link {
    width: 100%;
    display: flex;
    align-items: center;
    gap: 0.875rem;
    padding: 0.75rem 1rem;
    background: transparent;
    border: none;
    border-radius: var(--radius-md);
    color: var(--text-secondary);
    font-family: inherit;
    font-size: 0.9375rem;
    font-weight: 500;
    cursor: pointer;
    text-align: left;
    transition: all 0.2s;
  }

  .nav-link:hover {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
  }

  .nav-link.active {
    background-color: var(--primary);
    color: var(--primary-contrast);
    box-shadow: 0 4px 12px var(--primary-shadow);
  }

  .sidebar-footer {
    border-top: 1px solid var(--border-color);
    padding-top: 1rem;
    margin-top: auto;
  }

  .theme-toggle {
    width: 100%;
    display: flex;
    align-items: center;
    gap: 0.875rem;
    padding: 0.75rem 1rem;
    background: transparent;
    border: none;
    border-radius: var(--radius-md);
    color: var(--text-secondary);
    font-family: inherit;
    font-size: 0.9375rem;
    font-weight: 500;
    cursor: pointer;
    text-align: left;
    transition: all 0.2s;
  }

  .theme-toggle:hover {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
  }

  /* Mobile Layout Styles */
  .mobile-header {
    display: none;
  }

  @media (max-width: 768px) {
    .sidebar {
      display: none;
    }

    .mobile-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      height: 60px;
      padding: 0 1rem;
      background-color: var(--bg-card);
      border-bottom: 1px solid var(--border-color);
      box-sizing: border-box;
      width: 100%;
      position: sticky;
      top: 0;
      z-index: 100;
    }

    .mobile-header-left {
      display: flex;
      align-items: center;
      gap: 0.75rem;
    }

    .menu-toggle-btn {
      background: transparent;
      border: none;
      color: var(--text-primary);
      cursor: pointer;
      padding: 0.25rem;
      display: flex;
      align-items: center;
    }

    .mobile-brand {
      display: flex;
      align-items: center;
      gap: 0.5rem;
      font-weight: 700;
      font-size: 1.125rem;
      color: var(--text-primary);
    }

    .mobile-theme-toggle {
      background: transparent;
      border: none;
      color: var(--text-secondary);
      cursor: pointer;
      padding: 0.25rem;
      display: flex;
      align-items: center;
    }

    /* Mobile Drawer */
    .mobile-menu-overlay {
      position: fixed;
      top: 60px;
      left: 0;
      width: 100%;
      height: calc(100vh - 60px);
      background-color: rgba(15, 23, 42, 0.4);
      z-index: 99;
    }

    .mobile-menu {
      width: 100%;
      background-color: var(--bg-card);
      border-bottom: 1px solid var(--border-color);
      padding: 1rem;
      box-sizing: border-box;
      display: flex;
      flex-direction: column;
      gap: 1rem;
      box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
    }

    .mobile-nav-links {
      list-style: none;
      padding: 0;
      margin: 0;
      display: flex;
      flex-direction: column;
      gap: 0.25rem;
    }

    .mobile-nav-link {
      width: 100%;
      display: flex;
      align-items: center;
      gap: 0.75rem;
      padding: 0.75rem 1rem;
      background: transparent;
      border: none;
      border-radius: var(--radius-md);
      color: var(--text-secondary);
      font-family: inherit;
      font-size: 0.9375rem;
      font-weight: 500;
      cursor: pointer;
      text-align: left;
    }

    .mobile-nav-link.active {
      background-color: var(--primary-alpha);
      color: var(--primary);
    }
  }
</style>
