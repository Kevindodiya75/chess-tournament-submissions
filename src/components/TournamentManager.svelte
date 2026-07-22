<script>
  import { onMount } from 'svelte';
  import { 
    getTournaments, 
    getPlayers, 
    createTournament, 
    updateTournament, 
    deleteTournament, 
    getTournamentDetails, 
    saveTournamentRoster, 
    startTournament 
  } from '../api';
  import { Plus, Edit2, Trash2, X, Check, Calendar, Users, Swords, Play, Trophy } from 'lucide-svelte';

  export let onSelectTournament; // Callback to open active/completed tournament view

  let tournaments = [];
  let allPlayers = [];
  let nameInput = '';
  let dateInput = new Date().toISOString().split('T')[0];
  let totalRoundsInput = 3;

  let editingId = null;
  let editName = '';
  let editDate = '';

  let selectedTournamentForPlayers = null;
  let selectedPlayersMap = {}; // playerId -> boolean

  let feedbackMsg = '';
  let feedbackType = ''; // 'success' | 'error'

  onMount(async () => {
    await refreshData();
  });

  async function refreshData() {
    try {
      tournaments = await getTournaments();
      allPlayers = await getPlayers();
    } catch (err) {
      console.error(err);
      showFeedback('Failed to load tournaments list.', 'error');
    }
  }

  function showFeedback(msg, type = 'success') {
    feedbackMsg = msg;
    feedbackType = type;
    setTimeout(() => {
      feedbackMsg = '';
    }, 4000);
  }

  async function handleCreateTournament() {
    if (!nameInput.trim()) {
      showFeedback('Tournament name is required.', 'error');
      return;
    }

    try {
      await createTournament(nameInput.trim(), dateInput, totalRoundsInput);
      nameInput = '';
      dateInput = new Date().toISOString().split('T')[0];
      await refreshData();
      showFeedback('Tournament created in Draft mode!');
    } catch (err) {
      console.error(err);
      showFeedback('Failed to create tournament.', 'error');
    }
  }

  function startEdit(t) {
    editingId = t.id;
    editName = t.name;
    editDate = t.date;
  }

  function cancelEdit() {
    editingId = null;
  }

  async function saveEdit(id) {
    if (!editName.trim()) {
      showFeedback('Tournament name cannot be empty.', 'error');
      return;
    }

    try {
      await updateTournament(id, editName.trim(), editDate);
      editingId = null;
      await refreshData();
      showFeedback('Tournament updated successfully!');
    } catch (err) {
      console.error(err);
      showFeedback('Failed to update tournament.', 'error');
    }
  }

  async function handleDeleteTournament(id, name) {
    if (!confirm(`Are you sure you want to delete "${name}"? All historical match data for this tournament will be deleted.`)) {
      return;
    }

    try {
      await deleteTournament(id);
      if (selectedTournamentForPlayers?.id === id) {
        selectedTournamentForPlayers = null;
      }
      await refreshData();
      showFeedback(`Tournament "${name}" deleted.`);
    } catch (err) {
      console.error(err);
      showFeedback('Failed to delete tournament.', 'error');
    }
  }

  // Open player selection side panel / drawer
  async function managePlayers(t) {
    try {
      // Fetch details which includes the players roster array
      const details = await getTournamentDetails(t.id);
      selectedTournamentForPlayers = details;
      selectedPlayersMap = {};
      details.players.forEach(pId => {
        selectedPlayersMap[pId] = true;
      });
    } catch (err) {
      console.error(err);
      showFeedback('Failed to retrieve tournament details.', 'error');
    }
  }

  function closeManagePlayers() {
    selectedTournamentForPlayers = null;
  }

  async function savePlayers() {
    if (!selectedTournamentForPlayers) return;

    const assignedPlayerIds = Object.keys(selectedPlayersMap)
      .filter(id => selectedPlayersMap[id])
      .map(id => Number(id));

    try {
      await saveTournamentRoster(selectedTournamentForPlayers.id, assignedPlayerIds);
      await refreshData();
      selectedTournamentForPlayers = null;
      showFeedback('Tournament players updated!');
    } catch (err) {
      console.error(err);
      showFeedback('Failed to update roster.', 'error');
    }
  }

  async function handleStartTournament(t) {
    if (!t.player_count || t.player_count < 2) {
      showFeedback('At least 2 players must be assigned to start the tournament.', 'error');
      return;
    }

    try {
      await startTournament(t.id);
      showFeedback('Tournament started! Heading to gameplay...');
      onSelectTournament(t.id);
    } catch (err) {
      console.error(err);
      showFeedback('Failed to start tournament.', 'error');
    }
  }
</script>

<div class="tournament-manager fade-in-up">
  <div class="header-section">
    <div>
      <h2 class="section-title">Tournaments</h2>
      <p class="section-subtitle">Set up championships, enroll players, and run match pairings.</p>
    </div>
  </div>

  {#if feedbackMsg}
    <div class="feedback-toast {feedbackType}">
      <span>{feedbackMsg}</span>
    </div>
  {/if}

  <div class="manager-grid {selectedTournamentForPlayers ? 'with-sidebar' : ''}">
    <!-- Left Form Panel -->
    <div class="glass-panel form-card">
      <h3 class="card-title"><Plus size={18} /> Create Tournament</h3>
      <form on:submit|preventDefault={handleCreateTournament} class="mt-4">
        <div class="form-group">
          <label class="form-label" for="tName">Tournament Name</label>
          <input 
            type="text" 
            id="tName" 
            class="form-input" 
            placeholder="e.g., Summer Chess Open"
            bind:value={nameInput}
            required
          />
        </div>

        <div class="form-group">
          <label class="form-label" for="tDate">Start Date</label>
          <input 
            type="date" 
            id="tDate" 
            class="form-input" 
            bind:value={dateInput}
            required
          />
        </div>

        <div class="form-group">
          <label class="form-label" for="tRounds">Rounds count</label>
          <input 
            type="number" 
            id="tRounds" 
            class="form-input" 
            min="1" 
            max="10" 
            bind:value={totalRoundsInput}
            required
          />
        </div>

        <button type="submit" class="btn btn-primary w-100">
          <Plus size={16} /> Create Draft
        </button>
      </form>
    </div>

    <!-- Middle List Panel -->
    <div class="glass-panel table-card">
      <h3 class="card-title"><Swords size={18} /> Tournament List</h3>

      {#if tournaments.length === 0}
        <div class="empty-state">
          <p>No tournaments scheduled yet. Create a new tournament to get started.</p>
        </div>
      {:else}
        <div class="table-container mt-4">
          <table class="custom-table">
            <thead>
              <tr>
                <th>Tournament Details</th>
                <th>Status</th>
                <th>Enrolled</th>
                <th>Rounds</th>
                <th class="text-right">Actions</th>
              </tr>
            </thead>
            <tbody>
              {#each tournaments as t}
                <tr class={selectedTournamentForPlayers?.id === t.id ? 'highlighted-row' : ''}>
                  <td>
                    <div class="t-details">
                      {#if editingId === t.id}
                        <input 
                          type="text" 
                          class="form-input table-input" 
                          bind:value={editName}
                          required
                        />
                        <input 
                          type="date" 
                          class="form-input table-input mt-2" 
                          bind:value={editDate}
                          required
                        />
                      {:else}
                        <span class="t-name">{t.name}</span>
                        <span class="t-date"><Calendar size={12} /> {t.date}</span>
                      {/if}
                    </div>
                  </td>
                  <td>
                    <span class="badge badge-{t.status}">{t.status}</span>
                  </td>
                  <td>
                    <div class="enrolled-badge">
                      <Users size={12} />
                      <span>{t.player_count || 0} players</span>
                    </div>
                  </td>
                  <td>
                    <span class="round-count">
                      {#if t.status === 'draft'}
                        {t.totalRounds} rounds
                      {:else}
                        Round {t.currentRound} of {t.totalRounds}
                      {/if}
                    </span>
                  </td>
                  <td class="text-right">
                    <div class="action-buttons">
                      {#if editingId === t.id}
                        <button 
                          class="btn-icon btn-icon-success" 
                          on:click={() => saveEdit(t.id)}
                          title="Save Changes"
                        >
                          <Check size={16} />
                        </button>
                        <button 
                          class="btn-icon btn-icon-danger" 
                          on:click={cancelEdit}
                          title="Cancel Editing"
                        >
                          <X size={16} />
                        </button>
                      {:else}
                        {#if t.status === 'draft'}
                          <button 
                            class="btn btn-secondary btn-sm"
                            on:click={() => managePlayers(t)}
                            title="Enroll Competitors"
                          >
                            <Users size={14} /> Enlist
                          </button>
                          <button 
                            class="btn btn-accent btn-sm"
                            on:click={() => handleStartTournament(t)}
                            disabled={!t.player_count || t.player_count < 2}
                            title="Start Tournament"
                          >
                            <Play size={14} /> Start
                          </button>
                        {:else}
                          <button 
                            class="btn btn-primary btn-sm"
                            on:click={() => onSelectTournament(t.id)}
                            title="Manage / View Tournament"
                          >
                            {#if t.status === 'active'}
                              <Swords size={14} /> Play
                            {:else}
                              <Trophy size={14} /> Results
                            {/if}
                          </button>
                        {/if}
                        <button 
                          class="btn-icon btn-icon-primary" 
                          on:click={() => startEdit(t)}
                          title="Edit Details"
                          disabled={t.status !== 'draft'}
                        >
                          <Edit2 size={16} />
                        </button>
                        <button 
                          class="btn-icon btn-icon-danger" 
                          on:click={() => handleDeleteTournament(t.id, t.name)}
                          title="Delete Tournament"
                        >
                          <Trash2 size={16} />
                        </button>
                      {/if}
                    </div>
                  </td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      {/if}
    </div>

    <!-- Right Sidebar Drawer (Enrollment Selector) -->
    {#if selectedTournamentForPlayers}
      <div class="glass-panel sidebar-drawer fade-in-up">
        <div class="drawer-header">
          <h3 class="card-title"><Users size={18} /> Enlist Competitors</h3>
          <button class="btn-icon btn-icon-danger" on:click={closeManagePlayers}>
            <X size={16} />
          </button>
        </div>
        <p class="drawer-desc">Select players to compete in <strong>{selectedTournamentForPlayers.name}</strong>.</p>
        
        {#if allPlayers.length === 0}
          <div class="empty-state pt-4">
            <p>No players available. Please register players first in the Players tab.</p>
          </div>
        {:else}
          <div class="players-checklist mt-4">
            {#each allPlayers as p}
              <label class="player-checkbox-row">
                <input 
                  type="checkbox" 
                  class="checkbox-input" 
                  bind:checked={selectedPlayersMap[p.id]}
                />
                <div class="player-checkbox-info">
                  <span class="player-checkbox-name">{p.name}</span>
                  <span class="player-checkbox-rating">ELO {p.rating}</span>
                </div>
              </label>
            {/each}
          </div>
          <div class="drawer-actions mt-4">
            <button class="btn btn-secondary w-50" on:click={closeManagePlayers}>Cancel</button>
            <button class="btn btn-primary w-50" on:click={savePlayers}>Save Roster</button>
          </div>
        {/if}
      </div>
    {/if}
  </div>
</div>

<style>
  .tournament-manager {
    max-width: 1200px;
    margin: 40px auto;
    padding: 0 20px;
  }

  .header-section {
    margin-bottom: 30px;
  }

  .section-title {
    font-size: 2rem;
    background: linear-gradient(135deg, white, var(--text-secondary));
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
  }

  .section-subtitle {
    color: var(--text-secondary);
    margin-top: 4px;
  }

  .manager-grid {
    display: grid;
    grid-template-columns: 350px 1fr;
    gap: 30px;
    align-items: start;
    transition: var(--transition-smooth);
  }

  .manager-grid.with-sidebar {
    grid-template-columns: 320px 1fr 340px;
  }

  .form-card {
    position: sticky;
    top: 100px;
  }

  .card-title {
    display: flex;
    align-items: center;
    gap: 10px;
    font-size: 1.2rem;
    font-weight: 600;
  }

  .w-100 {
    width: 100%;
  }
  .w-50 {
    width: 50%;
  }

  .mt-2 {
    margin-top: 8px;
  }
  .mt-4 {
    margin-top: 20px;
  }
  .pt-4 {
    padding-top: 20px;
  }

  .empty-state {
    padding: 60px 20px;
    text-align: center;
    color: var(--text-secondary);
  }

  .t-details {
    display: flex;
    flex-direction: column;
    gap: 4px;
  }

  .t-name {
    font-weight: 700;
    font-size: 1.05rem;
    color: var(--text-primary);
  }

  .t-date {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 0.8rem;
    color: var(--text-muted);
  }

  .enrolled-badge {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    background: rgba(255, 255, 255, 0.04);
    border: 1px solid rgba(255, 255, 255, 0.08);
    padding: 4px 10px;
    border-radius: var(--radius-sm);
    font-size: 0.85rem;
    color: var(--text-secondary);
  }

  .round-count {
    font-weight: 500;
    font-size: 0.9rem;
    color: var(--text-secondary);
  }

  .highlighted-row {
    background: rgba(99, 102, 241, 0.05) !important;
  }

  /* Action Buttons */
  .action-buttons {
    display: inline-flex;
    align-items: center;
    gap: 8px;
  }

  .btn-sm {
    padding: 6px 12px;
    font-size: 0.85rem;
    border-radius: 8px;
  }

  .btn-icon {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 32px;
    height: 32px;
    border-radius: var(--radius-sm);
    border: 1px solid transparent;
    cursor: pointer;
    background: transparent;
    transition: var(--transition-smooth);
  }

  .btn-icon-primary {
    color: var(--text-secondary);
    background: rgba(255, 255, 255, 0.03);
    border-color: rgba(255, 255, 255, 0.05);
  }

  .btn-icon-primary:hover:not(:disabled) {
    color: white;
    background: var(--primary);
    border-color: var(--primary);
  }

  .btn-icon-success {
    color: var(--success);
    background: rgba(16, 185, 129, 0.05);
    border-color: rgba(16, 185, 129, 0.1);
  }

  .btn-icon-success:hover {
    color: white;
    background: var(--success);
    border-color: var(--success);
  }

  .btn-icon-danger {
    color: var(--error);
    background: rgba(239, 68, 68, 0.05);
    border-color: rgba(239, 68, 68, 0.1);
  }

  .btn-icon-danger:hover {
    color: white;
    background: var(--error);
    border-color: var(--error);
  }

  /* Sidebar Drawer */
  .sidebar-drawer {
    display: flex;
    flex-direction: column;
    max-height: calc(100vh - 160px);
    position: sticky;
    top: 100px;
  }

  .drawer-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-bottom: 1px solid var(--glass-border);
    padding-bottom: 12px;
  }

  .drawer-desc {
    font-size: 0.85rem;
    color: var(--text-secondary);
    margin-top: 8px;
  }

  .players-checklist {
    flex: 1;
    overflow-y: auto;
    display: flex;
    flex-direction: column;
    gap: 8px;
    max-height: 350px;
    padding-right: 4px;
  }

  .player-checkbox-row {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 10px 12px;
    background: rgba(0, 0, 0, 0.15);
    border: 1px solid var(--glass-border);
    border-radius: var(--radius-md);
    cursor: pointer;
    transition: var(--transition-smooth);
  }

  .player-checkbox-row:hover {
    background: rgba(255, 255, 255, 0.03);
    border-color: rgba(255, 255, 255, 0.12);
  }

  .checkbox-input {
    accent-color: var(--primary);
    width: 18px;
    height: 18px;
    cursor: pointer;
  }

  .player-checkbox-info {
    display: flex;
    flex-direction: column;
  }

  .player-checkbox-name {
    font-size: 0.95rem;
    font-weight: 600;
  }

  .player-checkbox-rating {
    font-size: 0.75rem;
    color: var(--accent);
    font-family: monospace;
    font-weight: bold;
  }

  .drawer-actions {
    display: flex;
    gap: 12px;
    border-top: 1px solid var(--glass-border);
    padding-top: 16px;
  }

  /* Table Customizations */
  .table-input {
    padding: 6px 12px;
    font-size: 0.9rem;
    width: 100%;
  }

  /* Toast Feedback */
  .feedback-toast {
    position: fixed;
    bottom: 24px;
    right: 24px;
    background: var(--surface);
    border-left: 4px solid var(--primary);
    padding: 12px 24px;
    border-radius: var(--radius-sm);
    box-shadow: var(--shadow-lg);
    display: flex;
    align-items: center;
    z-index: 1000;
    font-weight: 500;
    animation: fadeInUp 0.3s ease-out;
  }

  .feedback-toast.success {
    border-left-color: var(--success);
    background: rgba(16, 185, 129, 0.1);
    backdrop-filter: blur(10px);
    border: 1px solid rgba(16, 185, 129, 0.2);
    border-left: 4px solid var(--success);
  }

  .feedback-toast.error {
    border-left-color: var(--error);
    background: rgba(239, 68, 68, 0.1);
    backdrop-filter: blur(10px);
    border: 1px solid rgba(239, 68, 68, 0.2);
    border-left: 4px solid var(--error);
  }

  @media (max-width: 992px) {
    .manager-grid.with-sidebar {
      grid-template-columns: 1fr;
    }
    .manager-grid {
      grid-template-columns: 1fr;
    }
    
    .form-card, .sidebar-drawer {
      position: static;
      max-height: none;
    }
  }
</style>
