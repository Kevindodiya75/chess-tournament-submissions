<script>
  import { Users, Trophy, Swords, ShieldAlert } from 'lucide-svelte';

  export let activeTab = 'dashboard';
</script>

<header class="nav-container fade-in-up">
  <div class="logo-area">
    <div class="logo-icon">
      <Trophy size={22} class="logo-trophy" />
    </div>
    <span class="logo-text">Grandmaster<span class="accent-text">Arena</span></span>
  </div>

  <nav class="nav-links">
    <button 
      class="nav-btn {activeTab === 'dashboard' ? 'active' : ''}" 
      on:click={() => activeTab = 'dashboard'}
    >
      <Trophy size={18} />
      <span>Leaderboard</span>
    </button>
    <button 
      class="nav-btn {activeTab === 'players' ? 'active' : ''}" 
      on:click={() => activeTab = 'players'}
    >
      <Users size={18} />
      <span>Players</span>
    </button>
    <button 
      class="nav-btn {activeTab === 'tournaments' ? 'active' : ''}" 
      on:click={() => activeTab = 'tournaments'}
    >
      <Swords size={18} />
      <span>Tournaments</span>
    </button>
  </nav>
</header>

<style>
  .nav-container {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 16px 40px;
    background: rgba(15, 23, 42, 0.4);
    backdrop-filter: blur(12px);
    border-bottom: 1px solid rgba(255, 255, 255, 0.05);
    position: sticky;
    top: 0;
    z-index: 100;
  }

  .logo-area {
    display: flex;
    align-items: center;
    gap: 12px;
  }

  .logo-icon {
    background: linear-gradient(135deg, var(--primary), var(--accent-secondary));
    padding: 8px;
    border-radius: var(--radius-md);
    display: flex;
    align-items: center;
    justify-content: center;
    box-shadow: 0 4px 15px rgba(99, 102, 241, 0.2);
  }

  :global(.logo-trophy) {
    color: white;
  }

  .logo-text {
    font-family: var(--font-heading);
    font-size: 1.3rem;
    font-weight: 800;
    letter-spacing: -0.01em;
    color: var(--text-primary);
  }

  .accent-text {
    color: var(--accent);
    background: linear-gradient(135deg, var(--accent), #f59e0b);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }

  .nav-links {
    display: flex;
    background: rgba(0, 0, 0, 0.25);
    border: 1px solid rgba(255, 255, 255, 0.05);
    padding: 4px;
    border-radius: var(--radius-md);
    gap: 4px;
  }

  .nav-btn {
    background: transparent;
    border: none;
    color: var(--text-secondary);
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 8px 16px;
    border-radius: var(--radius-sm);
    font-family: var(--font-heading);
    font-weight: 600;
    font-size: 0.9rem;
    cursor: pointer;
    transition: var(--transition-bounce);
  }

  .nav-btn:hover {
    color: var(--text-primary);
    background: rgba(255, 255, 255, 0.03);
  }

  .nav-btn.active {
    color: white;
    background: var(--primary);
    box-shadow: 0 4px 12px var(--primary-glow);
  }

  @media (max-width: 768px) {
    .nav-container {
      flex-direction: column;
      gap: 16px;
      padding: 16px 20px;
    }
    
    .nav-links {
      width: 100%;
      justify-content: space-around;
    }
  }
</style>
