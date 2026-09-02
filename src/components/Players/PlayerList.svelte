<script>
  import { onMount } from 'svelte';
  import { playerStore } from '../../stores/playerStore.js';
  import PlayerFormModal from './PlayerFormModal.svelte';

  let searchQuery = '';
  let ratingFilter = 'all'; // 'all', 'rated', 'unrated'
  let isModalOpen = false;
  let editingPlayer = null;
  let deleteConfirmPlayer = null;
  let errorMessage = '';

  onMount(() => {
    playerStore.load();
  });

  $: filteredPlayers = $playerStore.filter(player => {
    const matchesSearch = player.name.toLowerCase().includes(searchQuery.toLowerCase()) || 
                          (player.id && player.id.toString().includes(searchQuery));
    
    let matchesRating = true;
    if (ratingFilter === 'rated') matchesRating = player.fideRating !== null && player.fideRating > 0;
    if (ratingFilter === 'unrated') matchesRating = !player.fideRating;

    return matchesSearch && matchesRating;
  });

  function openCreateModal() {
    editingPlayer = null;
    isModalOpen = true;
  }

  function openEditModal(player) {
    editingPlayer = player;
    isModalOpen = true;
  }

  async function handleSavePlayer(data) {
    if (editingPlayer) {
      await playerStore.updatePlayer(editingPlayer.id, data);
    } else {
      await playerStore.addPlayer(data);
    }
  }

  async function confirmDelete() {
    if (!deleteConfirmPlayer) return;
    try {
      errorMessage = '';
      await playerStore.deletePlayer(deleteConfirmPlayer.id);
      deleteConfirmPlayer = null;
    } catch (err) {
      errorMessage = err.message;
      deleteConfirmPlayer = null;
    }
  }
</script>

<div class="players-container">
  <div class="action-header">
    <div>
      <h2 class="page-title">Registered Grandmasters</h2>
      <p class="subtitle">Manage roster of elite players and participants for official tournaments</p>
    </div>
    <button class="btn-primary" on:click={openCreateModal}>
      <span>⚡ Register Player</span>
    </button>
  </div>

  {#if errorMessage}
    <div class="error-alert">
      <span>⚠️ {errorMessage}</span>
      <button class="close-alert" on:click={() => errorMessage = ''}>&times;</button>
    </div>
  {/if}

  <div class="filter-bar glass-panel">
    <div class="search-box">
      <input 
        type="text" 
        class="input-field" 
        placeholder="🔍 Search by grandmaster name or ID..." 
        bind:value={searchQuery}
      />
    </div>

    <div class="filter-select">
      <select class="input-field" bind:value={ratingFilter}>
        <option value="all">⚡ All FIDE Ratings</option>
        <option value="rated">🏆 FIDE Rated Only</option>
        <option value="unrated">♟️ Unrated Only</option>
      </select>
    </div>
  </div>

  {#if filteredPlayers.length === 0}
    <div class="empty-state glass-panel">
      <div class="empty-icon">♟️</div>
      <h3>No grandmasters found</h3>
      <p>Try adjusting your search filter or register a new player to populate the roster.</p>
    </div>
  {:else}
    <div class="table-card glass-panel">
      <table class="player-table">
        <thead>
          <tr>
            <th>ID</th>
            <th>Grandmaster / Player</th>
            <th>FIDE Rating</th>
            <th>Registered Date</th>
            <th class="text-right">Actions</th>
          </tr>
        </thead>
        <tbody>
          {#each filteredPlayers as player (player.id)}
            <tr class="player-row">
              <td class="id-col">#{player.id}</td>
              <td class="name-col">
                <div class="player-avatar">♚</div>
                <div class="player-meta-title">
                  <strong>{player.name}</strong>
                </div>
              </td>
              <td>
                {#if player.fideRating}
                  <span class="rating-badge">⚡ {player.fideRating} ELO</span>
                {:else}
                  <span class="unrated-badge">Unrated</span>
                {/if}
              </td>
              <td class="date-col">{new Date(player.createdAt).toLocaleDateString(undefined, { year: 'numeric', month: 'short', day: 'numeric' })}</td>
              <td class="text-right actions-col">
                <button class="btn-action btn-edit" on:click={() => openEditModal(player)} title="Edit Player Details">✏️ Edit</button>
                <button class="btn-action btn-delete" on:click={() => deleteConfirmPlayer = player} title="Delete Player">🗑️ Delete</button>
              </td>
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
  {/if}
</div>

<!-- Player Create/Edit Modal -->
<PlayerFormModal 
  isOpen={isModalOpen}
  player={editingPlayer}
  onClose={() => isModalOpen = false}
  onSave={handleSavePlayer}
/>

<!-- Delete Confirmation Modal -->
{#if deleteConfirmPlayer}
  <div class="modal-backdrop">
    <div class="modal-card glass-panel">
      <h3>Delete Player Confirmation</h3>
      <p>Are you sure you want to remove grandmaster <strong>{deleteConfirmPlayer.name}</strong>? This action cannot be undone.</p>
      <div class="modal-actions">
        <button class="btn-secondary" on:click={() => deleteConfirmPlayer = null}>Cancel</button>
        <button class="btn-danger" on:click={confirmDelete}>Delete Player</button>
      </div>
    </div>
  </div>
{/if}

<style>
  .players-container {
    display: flex;
    flex-direction: column;
    gap: 1.5rem;
  }
  .action-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  .page-title {
    font-size: 1.8rem;
    background: var(--accent-gold-gradient);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }
  .subtitle {
    font-size: 0.9rem;
    color: var(--text-secondary);
  }
  .filter-bar {
    display: flex;
    gap: 1rem;
    padding: 0.9rem 1.2rem;
    border-radius: var(--radius-md);
  }
  .search-box { flex: 1; }
  .filter-select { width: 220px; }
  
  .table-card {
    border-radius: var(--radius-lg);
    overflow: hidden;
  }
  .player-table {
    width: 100%;
    border-collapse: collapse;
    text-align: left;
  }
  .player-table th, .player-table td {
    padding: 1.1rem 1.5rem;
    border-bottom: 1px solid var(--border-subtle);
  }
  .player-table th {
    background: rgba(10, 15, 26, 0.6);
    color: var(--text-tertiary);
    font-size: 0.75rem;
    text-transform: uppercase;
    letter-spacing: 0.08em;
    font-weight: 700;
  }
  .player-row:hover {
    background: rgba(255, 255, 255, 0.03);
  }
  .id-col { color: var(--text-tertiary); font-size: 0.85rem; font-weight: 700; }
  .name-col { display: flex; align-items: center; gap: 0.8rem; font-size: 1.05rem; }
  .player-avatar {
    width: 36px;
    height: 36px;
    background: rgba(245, 158, 11, 0.15);
    border: 1px solid rgba(245, 158, 11, 0.3);
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    color: var(--accent-gold);
    font-size: 1.2rem;
  }
  .rating-badge {
    background: rgba(245, 158, 11, 0.12);
    border: 1px solid rgba(245, 158, 11, 0.3);
    color: var(--accent-gold);
    padding: 0.3rem 0.7rem;
    border-radius: var(--radius-sm);
    font-weight: 800;
    font-size: 0.85rem;
    box-shadow: 0 0 10px rgba(245, 158, 11, 0.15);
  }
  .unrated-badge {
    color: var(--text-tertiary);
    font-style: italic;
    font-size: 0.85rem;
  }
  .date-col { color: var(--text-secondary); font-size: 0.85rem; }
  .text-right { text-align: right; }
  .actions-col { display: flex; justify-content: flex-end; gap: 0.5rem; }
  
  .btn-action {
    padding: 0.4rem 0.8rem;
    font-size: 0.8rem;
    border-radius: var(--radius-sm);
  }
  .btn-edit {
    background: rgba(255, 255, 255, 0.06);
    color: var(--text-primary);
    border: 1px solid var(--border-subtle);
  }
  .btn-edit:hover { background: rgba(255, 255, 255, 0.12); }
  .btn-delete {
    background: rgba(244, 63, 94, 0.12);
    color: var(--accent-rose);
    border: 1px solid rgba(244, 63, 94, 0.25);
  }
  .btn-delete:hover { background: rgba(244, 63, 94, 0.25); }

  .empty-state {
    text-align: center;
    padding: 4rem 1.5rem;
    border-radius: var(--radius-lg);
  }
  .empty-icon { font-size: 3.5rem; margin-bottom: 0.75rem; }
  .empty-state h3 { color: var(--accent-gold); margin-bottom: 0.4rem; }
  .empty-state p { color: var(--text-secondary); font-size: 0.95rem; }

  .error-alert {
    background: rgba(244, 63, 94, 0.15);
    border: 1px solid var(--accent-rose);
    color: #fecdd3;
    padding: 0.8rem 1.2rem;
    border-radius: var(--radius-md);
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  .close-alert { background: transparent; color: inherit; font-size: 1.2rem; }

  .modal-backdrop {
    position: fixed; top: 0; left: 0; width: 100vw; height: 100vh;
    background: rgba(0, 0, 0, 0.8); backdrop-filter: blur(8px);
    display: flex; align-items: center; justify-content: center; z-index: 1000;
  }
  .modal-card {
    padding: 2rem; border-radius: var(--radius-lg); max-width: 440px; width: 100%;
    display: flex; flex-direction: column; gap: 1.2rem;
  }
  .modal-actions { display: flex; justify-content: flex-end; gap: 0.75rem; margin-top: 0.5rem; }
</style>
