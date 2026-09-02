<script>
  export let activeTab = 'tournaments';
  export let onSelectTab;
</script>

<header class="navbar">
  <div class="nav-container">
    <div class="logo" on:click={() => onSelectTab('tournaments')}>
      <div class="logo-badge">♔</div>
      <div class="logo-text">
        <span class="title">CHESS ARENA</span>
        <span class="subtitle">GRANDMASTER CHAMPIONSHIP ENGINE</span>
      </div>
    </div>

    <nav class="nav-links">
      <button 
        class="nav-btn {activeTab === 'tournaments' ? 'active' : ''}"
        on:click={() => onSelectTab('tournaments')}
      >
        🏆 Tournaments
      </button>
      <button 
        class="nav-btn {activeTab === 'players' ? 'active' : ''}"
        on:click={() => onSelectTab('players')}
      >
        ♟️ Grandmaster Roster
      </button>
    </nav>
  </div>
</header>

<style>
  .navbar {
    border-bottom: 1px solid var(--border-subtle);
    background: var(--bg-dark-surface);
    padding: 0.8rem 1.5rem;
    position: sticky;
    top: 0;
    z-index: 100;
  }
  .nav-container {
    max-width: 1200px;
    margin: 0 auto;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  .logo {
    display: flex;
    align-items: center;
    gap: 0.8rem;
    cursor: pointer;
  }
  .logo-badge {
    width: 36px;
    height: 36px;
    background: var(--accent-gold-gradient);
    color: #0b130e;
    border-radius: var(--radius-sm);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 1.4rem;
    font-weight: 900;
    box-shadow: var(--gold-glow);
  }
  .logo-text {
    display: flex;
    flex-direction: column;
  }
  .title {
    font-family: var(--font-heading);
    font-size: 1.15rem;
    font-weight: 800;
    color: var(--accent-gold);
    letter-spacing: 0.04em;
    line-height: 1.2;
  }
  .subtitle {
    font-size: 0.65rem;
    color: var(--text-secondary);
    font-family: var(--font-mono);
    letter-spacing: 0.06em;
    font-weight: 600;
  }
  .nav-links {
    display: flex;
    gap: 0.5rem;
    background: var(--bg-dark-base);
    padding: 0.3rem;
    border-radius: var(--radius-md);
    border: 1px solid var(--border-subtle);
  }
  .nav-btn {
    background: transparent;
    color: var(--text-secondary);
    padding: 0.5rem 1.1rem;
    font-size: 0.85rem;
    border-radius: var(--radius-sm);
    font-weight: 700;
  }
  .nav-btn:hover {
    color: var(--text-light);
    background: var(--bg-card);
  }
  .nav-btn.active {
    color: #0b130e;
    background: var(--accent-gold-gradient);
    font-weight: 800;
    box-shadow: var(--gold-glow);
  }
</style>
