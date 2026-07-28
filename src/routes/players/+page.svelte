<script>
  import { getPlayers, savePlayer, deletePlayer, getPlayerColor, getInitials } from '$lib/store.js';
  import { onMount } from 'svelte';

  let players = $state([]);
  let showModal = $state(false);
  let editingPlayer = $state(null);
  let toasts = $state([]);

  // Form fields
  let formName = $state('');
  let formRating = $state(1200);
  let formCountry = $state('');

  onMount(() => {
    players = getPlayers();
  });

  function openCreateModal() {
    editingPlayer = null;
    formName = '';
    formRating = 1200;
    formCountry = '';
    showModal = true;
  }

  function openEditModal(player) {
    editingPlayer = player;
    formName = player.name;
    formRating = player.rating;
    formCountry = player.country || '';
    showModal = true;
  }

  function handleSave() {
    if (!formName.trim()) {
      addToast('Please enter a player name', 'error');
      return;
    }

    const playerData = {
      name: formName.trim(),
      rating: parseInt(formRating) || 1200,
      country: formCountry.trim()
    };

    if (editingPlayer) {
      playerData.id = editingPlayer.id;
      players = savePlayer(playerData);
      addToast(`${playerData.name} updated successfully!`, 'success');
    } else {
      players = savePlayer(playerData);
      addToast(`${playerData.name} added successfully!`, 'success');
    }

    showModal = false;
  }

  function handleDelete(player) {
    if (confirm(`Are you sure you want to delete ${player.name}?`)) {
      players = deletePlayer(player.id);
      addToast(`${player.name} deleted`, 'info');
    }
  }

  function addToast(message, type = 'info') {
    const id = Date.now();
    toasts = [...toasts, { id, message, type }];
    setTimeout(() => {
      toasts = toasts.filter(t => t.id !== id);
    }, 3000);
  }
</script>

<svelte:head>
  <title>Players - ChessMaster</title>
  <meta name="description" content="Manage chess players - Add, edit, and remove players from the system" />
</svelte:head>

<div class="page-header">
  <h1>♟️ <span class="gradient-text">Players</span></h1>
  <p>Manage your chess players. Add, edit, or remove players from the system.</p>
</div>

<div class="action-bar">
  <span class="player-count">{players.length} player{players.length !== 1 ? 's' : ''} registered</span>
  <button class="btn btn-primary" onclick={openCreateModal} id="add-player-btn">
    ➕ Add Player
  </button>
</div>

{#if players.length > 0}
  <div class="table-wrapper fade-in">
    <table>
      <thead>
        <tr>
          <th>Player</th>
          <th>Rating</th>
          <th>Country</th>
          <th>Added</th>
          <th style="text-align: right">Actions</th>
        </tr>
      </thead>
      <tbody>
        {#each players as player, i}
          <tr class="slide-up" style="animation-delay: {i * 50}ms">
            <td>
              <div class="player-info">
                <div class="player-avatar" style="background: {getPlayerColor(player.name)}20; color: {getPlayerColor(player.name)}">
                  {getInitials(player.name)}
                </div>
                <span class="player-name">{player.name}</span>
              </div>
            </td>
            <td>
              <span class="rating-badge">⭐ {player.rating}</span>
            </td>
            <td>
              <span class="country-text">{player.country || '—'}</span>
            </td>
            <td>
              <span class="date-text">
                {new Date(player.createdAt).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })}
              </span>
            </td>
            <td>
              <div class="table-actions">
                <button class="btn btn-secondary btn-sm" onclick={() => openEditModal(player)} id="edit-player-{player.id}" title="Edit">
                  ✏️ Edit
                </button>
                <button class="btn btn-danger btn-sm" onclick={() => handleDelete(player)} id="delete-player-{player.id}" title="Delete">
                  🗑️
                </button>
              </div>
            </td>
          </tr>
        {/each}
      </tbody>
    </table>
  </div>
{:else}
  <div class="empty-state fade-in">
    <div class="icon">♟️</div>
    <h3>No Players Yet</h3>
    <p>Add your first chess player to get started.</p>
    <button class="btn btn-primary btn-lg" onclick={openCreateModal} style="margin-top: 1rem;">
      ➕ Add Your First Player
    </button>
  </div>
{/if}

<!-- Modal -->
{#if showModal}
  <div class="modal-backdrop" onclick={(e) => { if (e.target === e.currentTarget) showModal = false; }} role="dialog" aria-modal="true">
    <div class="modal">
      <div class="modal-header">
        <h2>{editingPlayer ? '✏️ Edit Player' : '➕ New Player'}</h2>
        <button class="btn btn-icon btn-secondary" onclick={() => showModal = false}>✕</button>
      </div>

      <div class="form-group">
        <label class="form-label" for="player-name">Player Name *</label>
        <input
          type="text"
          id="player-name"
          class="form-input"
          bind:value={formName}
          placeholder="e.g., Magnus Carlsen"
          autofocus
        />
      </div>

      <div class="form-row">
        <div class="form-group">
          <label class="form-label" for="player-rating">Rating</label>
          <input
            type="number"
            id="player-rating"
            class="form-input"
            bind:value={formRating}
            min="100"
            max="3000"
            placeholder="1200"
          />
        </div>
        <div class="form-group">
          <label class="form-label" for="player-country">Country</label>
          <input
            type="text"
            id="player-country"
            class="form-input"
            bind:value={formCountry}
            placeholder="e.g., Norway"
          />
        </div>
      </div>

      <div class="modal-actions">
        <button class="btn btn-secondary" onclick={() => showModal = false}>Cancel</button>
        <button class="btn btn-primary" onclick={handleSave} id="save-player-btn">
          {editingPlayer ? '💾 Save Changes' : '➕ Add Player'}
        </button>
      </div>
    </div>
  </div>
{/if}

<!-- Toasts -->
{#if toasts.length > 0}
  <div class="toast-container">
    {#each toasts as toast}
      <div class="toast toast-{toast.type}">
        {toast.message}
      </div>
    {/each}
  </div>
{/if}

<style>
  .player-count {
    font-size: 0.9rem;
    color: var(--color-text-muted);
  }

  .player-name {
    font-weight: 600;
  }

  .rating-badge {
    font-weight: 600;
    font-size: 0.9rem;
    color: var(--color-accent-gold);
  }

  .country-text {
    color: var(--color-text-secondary);
    font-size: 0.9rem;
  }

  .date-text {
    color: var(--color-text-muted);
    font-size: 0.85rem;
  }

  .table-actions {
    display: flex;
    gap: var(--space-xs);
    justify-content: flex-end;
  }
</style>
