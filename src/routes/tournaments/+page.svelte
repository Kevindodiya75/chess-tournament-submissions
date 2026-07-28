<script>
  import { getTournaments, saveTournament, deleteTournament, getPlayers } from '$lib/store.js';
  import { onMount } from 'svelte';

  let tournaments = $state([]);
  let players = $state([]);
  let showModal = $state(false);
  let editingTournament = $state(null);
  let toasts = $state([]);

  // Form fields
  let formName = $state('');
  let formDate = $state('');
  let formDescription = $state('');

  onMount(() => {
    tournaments = getTournaments();
    players = getPlayers();
    // Default date to today
    formDate = new Date().toISOString().split('T')[0];
  });

  function openCreateModal() {
    editingTournament = null;
    formName = '';
    formDate = new Date().toISOString().split('T')[0];
    formDescription = '';
    showModal = true;
  }

  function openEditModal(tournament) {
    editingTournament = tournament;
    formName = tournament.name;
    formDate = tournament.date;
    formDescription = tournament.description || '';
    showModal = true;
  }

  function handleSave() {
    if (!formName.trim()) {
      addToast('Please enter a tournament name', 'error');
      return;
    }
    if (!formDate) {
      addToast('Please select a date', 'error');
      return;
    }

    const tournamentData = {
      name: formName.trim(),
      date: formDate,
      description: formDescription.trim()
    };

    if (editingTournament) {
      tournamentData.id = editingTournament.id;
      tournamentData.playerIds = editingTournament.playerIds;
      tournamentData.matches = editingTournament.matches;
      tournamentData.status = editingTournament.status;
      tournaments = saveTournament(tournamentData);
      addToast(`${tournamentData.name} updated!`, 'success');
    } else {
      tournaments = saveTournament(tournamentData);
      addToast(`${tournamentData.name} created!`, 'success');
    }

    showModal = false;
  }

  function handleDelete(tournament) {
    if (confirm(`Are you sure you want to delete "${tournament.name}"?`)) {
      tournaments = deleteTournament(tournament.id);
      addToast(`${tournament.name} deleted`, 'info');
    }
  }

  function getStatusLabel(status) {
    return { pending: 'Pending', active: 'In Progress', completed: 'Completed' }[status] || status;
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
  <title>Tournaments - ChessMaster</title>
  <meta name="description" content="Manage chess tournaments - Create, edit, and track tournament progress" />
</svelte:head>

<div class="page-header">
  <h1>🏆 <span class="gradient-text">Tournaments</span></h1>
  <p>Create and manage chess tournaments. Add players, generate matches, and view rankings.</p>
</div>

<div class="action-bar">
  <span class="tournament-count">{tournaments.length} tournament{tournaments.length !== 1 ? 's' : ''}</span>
  <button class="btn btn-primary" onclick={openCreateModal} id="create-tournament-btn">
    ➕ Create Tournament
  </button>
</div>

{#if tournaments.length > 0}
  <div class="grid-2 fade-in">
    {#each tournaments as tournament, i}
      <div class="card tournament-card slide-up" style="animation-delay: {i * 80}ms">
        <div class="card-header">
          <div>
            <h3 class="card-title">{tournament.name}</h3>
            <div class="card-subtitle">
              📅 {new Date(tournament.date).toLocaleDateString('en-US', { year: 'numeric', month: 'long', day: 'numeric' })}
            </div>
          </div>
          <span class="badge" class:badge-active={tournament.status === 'active'} class:badge-completed={tournament.status === 'completed'} class:badge-pending={tournament.status === 'pending'}>
            {getStatusLabel(tournament.status)}
          </span>
        </div>

        {#if tournament.description}
          <p class="tournament-desc">{tournament.description}</p>
        {/if}

        <div class="tournament-stats">
          <div class="t-stat">
            <span class="t-stat-value">{tournament.playerIds?.length || 0}</span>
            <span class="t-stat-label">Players</span>
          </div>
          <div class="t-stat">
            <span class="t-stat-value">{tournament.matches?.length || 0}</span>
            <span class="t-stat-label">Matches</span>
          </div>
          <div class="t-stat">
            <span class="t-stat-value">{tournament.matches?.filter(m => m.status === 'completed').length || 0}</span>
            <span class="t-stat-label">Completed</span>
          </div>
        </div>

        <div class="tournament-actions">
          <a href="/tournaments/{tournament.id}" class="btn btn-primary btn-sm" id="view-tournament-{tournament.id}">
            👁️ View Details
          </a>
          <button class="btn btn-secondary btn-sm" onclick={() => openEditModal(tournament)} id="edit-tournament-{tournament.id}">
            ✏️
          </button>
          <button class="btn btn-danger btn-sm" onclick={() => handleDelete(tournament)} id="delete-tournament-{tournament.id}">
            🗑️
          </button>
        </div>
      </div>
    {/each}
  </div>
{:else}
  <div class="empty-state fade-in">
    <div class="icon">🏆</div>
    <h3>No Tournaments Yet</h3>
    <p>Create your first chess tournament to get started.</p>
    {#if players.length === 0}
      <p style="color: var(--color-accent-gold); margin-top: 0.5rem; font-size: 0.85rem;">
        💡 Tip: Add some players first on the <a href="/players">Players</a> page.
      </p>
    {/if}
    <button class="btn btn-primary btn-lg" onclick={openCreateModal} style="margin-top: 1rem;">
      ➕ Create Your First Tournament
    </button>
  </div>
{/if}

<!-- Modal -->
{#if showModal}
  <div class="modal-backdrop" onclick={(e) => { if (e.target === e.currentTarget) showModal = false; }} role="dialog" aria-modal="true">
    <div class="modal">
      <div class="modal-header">
        <h2>{editingTournament ? '✏️ Edit Tournament' : '➕ New Tournament'}</h2>
        <button class="btn btn-icon btn-secondary" onclick={() => showModal = false}>✕</button>
      </div>

      <div class="form-group">
        <label class="form-label" for="tournament-name">Tournament Name *</label>
        <input
          type="text"
          id="tournament-name"
          class="form-input"
          bind:value={formName}
          placeholder="e.g., Summer Chess Championship"
          autofocus
        />
      </div>

      <div class="form-group">
        <label class="form-label" for="tournament-date">Date *</label>
        <input
          type="date"
          id="tournament-date"
          class="form-input"
          bind:value={formDate}
        />
      </div>

      <div class="form-group">
        <label class="form-label" for="tournament-desc">Description</label>
        <input
          type="text"
          id="tournament-desc"
          class="form-input"
          bind:value={formDescription}
          placeholder="Optional description..."
        />
      </div>

      <div class="modal-actions">
        <button class="btn btn-secondary" onclick={() => showModal = false}>Cancel</button>
        <button class="btn btn-primary" onclick={handleSave} id="save-tournament-btn">
          {editingTournament ? '💾 Save Changes' : '➕ Create Tournament'}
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
  .tournament-count {
    font-size: 0.9rem;
    color: var(--color-text-muted);
  }

  .tournament-desc {
    font-size: 0.9rem;
    color: var(--color-text-secondary);
    margin-bottom: var(--space-md);
  }

  .tournament-stats {
    display: flex;
    gap: var(--space-lg);
    margin-bottom: var(--space-lg);
    padding: var(--space-md) 0;
    border-top: 1px solid var(--color-border);
    border-bottom: 1px solid var(--color-border);
  }

  .t-stat {
    display: flex;
    flex-direction: column;
    align-items: center;
  }

  .t-stat-value {
    font-family: var(--font-heading);
    font-weight: 700;
    font-size: 1.3rem;
    color: var(--color-text-primary);
  }

  .t-stat-label {
    font-size: 0.75rem;
    color: var(--color-text-muted);
    text-transform: uppercase;
    letter-spacing: 0.05em;
  }

  .tournament-actions {
    display: flex;
    gap: var(--space-sm);
  }

  .tournament-card {
    display: flex;
    flex-direction: column;
  }

  .tournament-card:hover {
    transform: translateY(-3px);
  }
</style>
