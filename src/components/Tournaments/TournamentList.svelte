<script>
  import { onMount } from 'svelte';
  import { db } from '../../db/database.js';
  import { tournamentStore } from '../../stores/tournamentStore.js';
  import TournamentFormModal from './TournamentFormModal.svelte';
  import PlayerSelectionModal from './PlayerSelectionModal.svelte';
  import TournamentDetail from './TournamentDetail.svelte';

  let statusFilter = 'all'; // 'all', 'Draft', 'In Progress', 'Completed'
  let isFormModalOpen = false;
  let isPlayerModalOpen = false;
  let editingTournament = null;
  let selectedTournamentForPlayers = null;
  let selectedActiveTournament = null;
  let deleteConfirmTournament = null;
  let errorMessage = '';

  let playerCountsMap = {};

  onMount(async () => {
    await tournamentStore.load();
    await loadPlayerCounts();
  });

  async function loadPlayerCounts() {
    const counts = {};
    const assignments = await db.tournament_players.toArray();
    assignments.forEach(a => {
      counts[a.tournamentId] = (counts[a.tournamentId] || 0) + 1;
    });
    playerCountsMap = counts;
  }

  $: filteredTournaments = $tournamentStore.filter(t => {
    if (statusFilter === 'all') return true;
    return t.status === statusFilter;
  });

  function openCreateModal() {
    editingTournament = null;
    isFormModalOpen = true;
  }

  function openEditModal(t) {
    editingTournament = t;
    isFormModalOpen = true;
  }

  function openPlayerModal(t) {
    selectedTournamentForPlayers = t;
    isPlayerModalOpen = true;
  }

  async function handleSaveTournament(data) {
    if (editingTournament) {
      await tournamentStore.updateTournament(editingTournament.id, data);
    } else {
      await tournamentStore.createTournament(data);
    }
  }

  async function handleStartTournament(t) {
    try {
      errorMessage = '';
      await tournamentStore.startTournament(t.id);
      selectedActiveTournament = await db.tournaments.get(t.id);
    } catch (err) {
      errorMessage = err.message;
    }
  }

  async function confirmDelete() {
    if (!deleteConfirmTournament) return;
    try {
      errorMessage = '';
      await tournamentStore.deleteTournament(deleteConfirmTournament.id);
      deleteConfirmTournament = null;
    } catch (err) {
      errorMessage = err.message;
      deleteConfirmTournament = null;
    }
  }

  async function handlePlayerModalClose() {
    isPlayerModalOpen = false;
    await loadPlayerCounts();
  }
</script>

{#if selectedActiveTournament}
  <TournamentDetail 
    tournament={selectedActiveTournament} 
    onBack={async () => {
      selectedActiveTournament = null;
      await tournamentStore.load();
      await loadPlayerCounts();
    }} 
  />
{:else}
  <div class="tournaments-container">
    <div class="action-header">
      <div>
        <h2 class="page-title">Tournaments Dashboard</h2>
        <p class="subtitle">Organize grandmaster pairings, track rounds, and crown champions</p>
      </div>
      <button class="btn-primary" on:click={openCreateModal}>
        <span>🏆 Create Tournament</span>
      </button>
    </div>

    {#if errorMessage}
      <div class="error-alert">
        <span>⚠️ {errorMessage}</span>
        <button class="close-alert" on:click={() => errorMessage = ''}>&times;</button>
      </div>
    {/if}

    <div class="filter-bar glass-panel">
      <button class="filter-tab {statusFilter === 'all' ? 'active' : ''}" on:click={() => statusFilter = 'all'}>
        All Tournaments
      </button>
      <button class="filter-tab {statusFilter === 'Draft' ? 'active' : ''}" on:click={() => statusFilter = 'Draft'}>
        Drafts
      </button>
      <button class="filter-tab {statusFilter === 'In Progress' ? 'active' : ''}" on:click={() => statusFilter = 'In Progress'}>
        ⚡ Live / In Progress
      </button>
      <button class="filter-tab {statusFilter === 'Completed' ? 'active' : ''}" on:click={() => statusFilter = 'Completed'}>
        👑 Completed
      </button>
    </div>

    {#if filteredTournaments.length === 0}
      <div class="empty-state glass-panel">
        <div class="empty-icon">🏆</div>
        <h3>No tournaments found</h3>
        <p>Create a new tournament to start registering players and generating pairings.</p>
      </div>
    {:else}
      <div class="tournament-grid">
        {#each filteredTournaments as t (t.id)}
          <div class="tournament-card glass-panel">
            <div class="card-glow"></div>
            <div class="card-top">
              <span class="badge badge-{t.status.toLowerCase().replace(' ', '-')}">
                {#if t.status === 'In Progress'}⚡ LIVE{:else if t.status === 'Completed'}👑 FINAL{:else}📝 DRAFT{/if}
              </span>
              <span class="card-date">📅 {t.date}</span>
            </div>

            <h3 class="card-title">{t.name}</h3>

            <div class="card-meta">
              <div class="meta-item">
                <span class="meta-label">Enrolled Players</span>
                <span class="meta-value">♟ {playerCountsMap[t.id] || 0}</span>
              </div>
              <div class="meta-item">
                <span class="meta-label">Tournament Rounds</span>
                <span class="meta-value">🔄 {t.currentRound} / {t.totalRounds}</span>
              </div>
            </div>

            <div class="card-actions">
              {#if t.status === 'Draft'}
                <button class="btn-secondary btn-sm" on:click={() => openPlayerModal(t)}>
                  👥 Enrol Players ({(playerCountsMap[t.id] || 0)})
                </button>
                <button class="btn-primary btn-sm" on:click={() => handleStartTournament(t)}>
                  ▶ Start Tournament
                </button>
                <div class="icon-group">
                  <button class="btn-icon btn-edit" on:click={() => openEditModal(t)} title="Edit Details">✏️</button>
                  <button class="btn-icon btn-delete" on:click={() => deleteConfirmTournament = t} title="Delete">🗑️</button>
                </div>
              {:else}
                <button class="btn-primary btn-sm btn-full" on:click={() => selectedActiveTournament = t}>
                  {t.status === 'Completed' ? '🏆 View Standings & Winner Podium' : '⚔️ Manage Live Round Matches'}
                </button>
              {/if}
            </div>
          </div>
        {/each}
      </div>
    {/if}
  </div>
{/if}

<TournamentFormModal 
  isOpen={isFormModalOpen}
  tournament={editingTournament}
  onClose={() => isFormModalOpen = false}
  onSave={handleSaveTournament}
/>

<PlayerSelectionModal 
  isOpen={isPlayerModalOpen}
  tournament={selectedTournamentForPlayers}
  onClose={handlePlayerModalClose}
/>

{#if deleteConfirmTournament}
  <div class="modal-backdrop">
    <div class="modal-card glass-panel">
      <h3>Delete Tournament Confirmation</h3>
      <p>Are you sure you want to delete tournament <strong>{deleteConfirmTournament.name}</strong>?</p>
      <div class="modal-actions">
        <button class="btn-secondary" on:click={() => deleteConfirmTournament = null}>Cancel</button>
        <button class="btn-danger" on:click={confirmDelete}>Delete Tournament</button>
      </div>
    </div>
  </div>
{/if}

<style>
  .tournaments-container { display: flex; flex-direction: column; gap: 1.5rem; }
  .action-header { display: flex; justify-content: space-between; align-items: center; }
  .page-title {
    font-size: 1.8rem;
    background: var(--accent-gold-gradient);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }
  .subtitle { font-size: 0.9rem; color: var(--text-secondary); }

  .filter-bar { display: flex; gap: 0.6rem; padding: 0.6rem; border-radius: var(--radius-md); }
  .filter-tab { background: transparent; color: var(--text-secondary); padding: 0.5rem 1.1rem; font-size: 0.85rem; border-radius: var(--radius-sm); }
  .filter-tab:hover { color: var(--text-primary); background: rgba(255, 255, 255, 0.05); }
  .filter-tab.active { background: var(--accent-gold-gradient); color: #090d14; font-weight: 800; }

  .tournament-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(340px, 1fr)); gap: 1.5rem; }
  .tournament-card {
    position: relative;
    border-radius: var(--radius-lg); padding: 1.5rem; display: flex; flex-direction: column; gap: 1.2rem;
    transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1); overflow: hidden;
  }
  .tournament-card:hover { transform: translateY(-4px); border-color: rgba(245, 158, 11, 0.4); box-shadow: var(--gold-glow); }
  .card-top { display: flex; justify-content: space-between; align-items: center; }
  .card-date { font-size: 0.8rem; color: var(--text-secondary); font-weight: 600; }
  .card-title { font-size: 1.35rem; color: var(--text-primary); font-family: var(--font-heading); font-weight: 700; line-height: 1.3; }
  
  .card-meta { display: flex; gap: 1.5rem; background: rgba(10, 15, 26, 0.7); padding: 0.75rem 1rem; border-radius: var(--radius-md); border: 1px solid var(--border-subtle); }
  .meta-item { display: flex; flex-direction: column; flex: 1; }
  .meta-label { font-size: 0.7rem; color: var(--text-tertiary); text-transform: uppercase; font-weight: 700; }
  .meta-value { font-size: 1rem; font-weight: 800; color: var(--accent-gold); }

  .card-actions { display: flex; gap: 0.6rem; align-items: center; margin-top: auto; flex-wrap: wrap; }
  .btn-sm { font-size: 0.85rem; padding: 0.55rem 0.9rem; }
  .btn-full { width: 100%; justify-content: center; }
  .icon-group { display: flex; gap: 0.4rem; margin-left: auto; }
  .btn-icon { padding: 0.45rem 0.6rem; font-size: 0.85rem; border-radius: var(--radius-sm); }
  .btn-edit { background: rgba(255, 255, 255, 0.06); color: var(--text-primary); border: 1px solid var(--border-subtle); }
  .btn-delete { background: rgba(244, 63, 94, 0.12); color: var(--accent-rose); border: 1px solid rgba(244, 63, 94, 0.25); }

  .empty-state { text-align: center; padding: 4rem 1.5rem; border-radius: var(--radius-lg); }
  .empty-icon { font-size: 3.5rem; margin-bottom: 0.75rem; }
  .empty-state h3 { color: var(--accent-gold); margin-bottom: 0.4rem; }
  .empty-state p { color: var(--text-secondary); font-size: 0.95rem; }

  .error-alert { background: rgba(244, 63, 94, 0.15); border: 1px solid var(--accent-rose); color: #fecdd3; padding: 0.8rem 1.2rem; border-radius: var(--radius-md); display: flex; justify-content: space-between; align-items: center; }
  .close-alert { background: transparent; color: inherit; font-size: 1.2rem; }

  .modal-backdrop { position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background: rgba(0,0,0,0.8); backdrop-filter: blur(8px); display: flex; align-items: center; justify-content: center; z-index: 1000; }
  .modal-card { padding: 2rem; border-radius: var(--radius-lg); max-width: 440px; width: 100%; display: flex; flex-direction: column; gap: 1.2rem; }
  .modal-actions { display: flex; justify-content: flex-end; gap: 0.75rem; margin-top: 0.5rem; }
</style>
