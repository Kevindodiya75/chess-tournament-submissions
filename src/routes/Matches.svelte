<script>
  import MatchGenerator from '../components/Match/MatchGenerator.svelte';
  import MatchHistory from '../components/Match/MatchHistory.svelte';
  import Icon from '../components/UI/Icon.svelte';

  // Toggle tab: 'generator' | 'history'
  let activeTab = $state('generator');
</script>

<div class="matches-page">
  <div class="page-header">
    <h1 class="page-title">Match Manager</h1>
    <p class="page-subtitle">Generate round-by-round pairings, record game results, and review past matches.</p>
  </div>

  <!-- Tabs Navigation -->
  <div class="tabs-nav">
    <button 
      class="tab-btn {activeTab === 'generator' ? 'active' : ''}" 
      onclick={() => activeTab = 'generator'}
    >
      <Icon name="matches" size={18} />
      <span>Generate Pairings</span>
    </button>
    <button 
      class="tab-btn {activeTab === 'history' ? 'active' : ''}" 
      onclick={() => activeTab = 'history'}
    >
      <Icon name="calendar" size={18} />
      <span>Match History</span>
    </button>
  </div>

  <!-- Content Workspace -->
  <div class="tab-content" style="margin-top: 1.5rem;">
    {#if activeTab === 'generator'}
      <MatchGenerator />
    {:else}
      <MatchHistory />
    {/if}
  </div>
</div>

<style>
  .matches-page {
    width: 100%;
    display: flex;
    flex-direction: column;
  }

  .tabs-nav {
    display: flex;
    border-bottom: 1px solid var(--border-color);
    margin-top: 1.5rem;
    gap: 1rem;
  }

  .tab-btn {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    padding: 0.75rem 1rem;
    background: transparent;
    border: none;
    border-bottom: 2px solid transparent;
    cursor: pointer;
    font-family: inherit;
    font-size: 0.9375rem;
    font-weight: 600;
    color: var(--text-secondary);
    transition: all 0.2s;
    outline: none;
  }

  .tab-btn:hover {
    color: var(--text-primary);
  }

  .tab-btn.active {
    color: var(--primary);
    border-bottom-color: var(--primary);
  }
</style>
