<script>
  import { onMount } from 'svelte';
  import { getPlayers, addPlayer, updatePlayer, deletePlayer } from '../api';
  import { UserPlus, Edit2, Trash2, X, Check, Award, BarChart2 } from 'lucide-svelte';

  let players = [];
  let nameInput = '';
  let ratingInput = 1200;
  let editingId = null;
  let editName = '';
  let editRating = 1200;

  let feedbackMsg = '';
  let feedbackType = ''; // 'success' | 'error'

  onMount(async () => {
    await refreshPlayers();
  });

  async function refreshPlayers() {
    try {
      players = await getPlayers();
    } catch (err) {
      console.error(err);
      showFeedback('Failed to load players.', 'error');
    }
  }

  function showFeedback(msg, type = 'success') {
    feedbackMsg = msg;
    feedbackType = type;
    setTimeout(() => {
      feedbackMsg = '';
    }, 4000);
  }

  async function handleAddPlayer() {
    if (!nameInput.trim()) {
      showFeedback('Player name is required.', 'error');
      return;
    }

    try {
      await addPlayer(nameInput.trim(), ratingInput);
      nameInput = '';
      ratingInput = 1200;
      await refreshPlayers();
      showFeedback('Player added successfully!');
    } catch (err) {
      console.error(err);
      showFeedback(err.message || 'Failed to add player.', 'error');
    }
  }

  function startEdit(player) {
    editingId = player.id;
    editName = player.name;
    editRating = player.rating;
  }

  function cancelEdit() {
    editingId = null;
  }

  async function saveEdit(id) {
    if (!editName.trim()) {
      showFeedback('Player name cannot be empty.', 'error');
      return;
    }

    try {
      await updatePlayer(id, editName.trim(), editRating);
      editingId = null;
      await refreshPlayers();
      showFeedback('Player updated successfully!');
    } catch (err) {
      console.error(err);
      showFeedback(err.message || 'Failed to update player.', 'error');
    }
  }

  async function handleDeletePlayer(id, name) {
    if (!confirm(`Are you sure you want to delete "${name}"? This will remove them from all historical records.`)) {
      return;
    }

    try {
      await deletePlayer(id);
      await refreshPlayers();
      showFeedback(`Player "${name}" deleted.`);
    } catch (err) {
      console.error(err);
      showFeedback('Failed to delete player.', 'error');
    }
  }

  function calculateWinRate(p) {
    const total = p.wins + p.losses + p.draws;
    if (total === 0) return '0%';
    const pct = ((p.wins + p.draws * 0.5) / total) * 100;
    return `${pct.toFixed(0)}%`;
  }
</script>

<div class="player-manager-container fade-in-up">
  <div class="header-section">
    <div>
      <h2 class="section-title">Player Roster</h2>
      <p class="section-subtitle">Manage tournament competitors, ELO ratings, and lifetime records.</p>
    </div>
  </div>

  {#if feedbackMsg}
    <div class="feedback-toast {feedbackType}">
      <span>{feedbackMsg}</span>
    </div>
  {/if}

  <div class="manager-grid">
    <!-- Add Player Form -->
    <div class="glass-panel form-card">
      <h3 class="card-title"><UserPlus size={18} /> Register Competitor</h3>
      <form on:submit|preventDefault={handleAddPlayer} class="mt-4">
        <div class="form-group">
          <label class="form-label" for="playerName">Full Name</label>
          <input 
            type="text" 
            id="playerName" 
            class="form-input" 
            placeholder="e.g., Magnus Carlsen"
            bind:value={nameInput}
            required
          />
        </div>

        <div class="form-group">
          <label class="form-label" for="playerRating">Starting ELO Rating</label>
          <input 
            type="number" 
            id="playerRating" 
            class="form-input" 
            min="100" 
            max="4000" 
            bind:value={ratingInput}
            required
          />
        </div>

        <button type="submit" class="btn btn-primary w-100">
          <UserPlus size={16} /> Register Player
        </button>
      </form>
    </div>

    <!-- Players Table List -->
    <div class="glass-panel table-card">
      <div class="card-header">
        <h3 class="card-title"><BarChart2 size={18} /> Registered Players ({players.length})</h3>
      </div>

      {#if players.length === 0}
        <div class="empty-state">
          <p>No players registered yet. Add competitors using the registration form.</p>
        </div>
      {:else}
        <div class="table-container mt-4">
          <table class="custom-table">
            <thead>
              <tr>
                <th>Rank</th>
                <th>Name</th>
                <th>ELO Rating</th>
                <th class="text-center">W / D / L</th>
                <th class="text-center">Win Rate</th>
                <th class="text-right">Actions</th>
              </tr>
            </thead>
            <tbody>
              {#each players as player, index}
                <tr>
                  <td>
                    {#if index === 0}
                      <span class="rank-badge rank-1"><Award size={14} /> 1</span>
                    {:else if index === 1}
                      <span class="rank-badge rank-2">2</span>
                    {:else if index === 2}
                      <span class="rank-badge rank-3">3</span>
                    {:else}
                      <span class="rank-badge rank-other">{index + 1}</span>
                    {/if}
                  </td>
                  <td>
                    {#if editingId === player.id}
                      <input 
                        type="text" 
                        class="form-input table-input" 
                        bind:value={editName}
                        required
                      />
                    {:else}
                      <span class="player-name">{player.name}</span>
                    {/if}
                  </td>
                  <td>
                    {#if editingId === player.id}
                      <input 
                        type="number" 
                        class="form-input table-input rating-input" 
                        bind:value={editRating}
                        min="100"
                        max="4000"
                        required
                      />
                    {:else}
                      <span class="player-rating">{player.rating}</span>
                    {/if}
                  </td>
                  <td class="text-center">
                    <span class="stat-wins">{player.wins}</span>
                    <span class="stat-divider">/</span>
                    <span class="stat-draws">{player.draws}</span>
                    <span class="stat-divider">/</span>
                    <span class="stat-losses">{player.losses}</span>
                  </td>
                  <td class="text-center">
                    <span class="winrate-badge">{calculateWinRate(player)}</span>
                  </td>
                  <td class="text-right">
                    <div class="action-buttons">
                      {#if editingId === player.id}
                        <button 
                          class="btn-icon btn-icon-success" 
                          on:click={() => saveEdit(player.id)}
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
                        <button 
                          class="btn-icon btn-icon-primary" 
                          on:click={() => startEdit(player)}
                          title="Edit Player"
                        >
                          <Edit2 size={16} />
                        </button>
                        <button 
                          class="btn-icon btn-icon-danger" 
                          on:click={() => handleDeletePlayer(player.id, player.name)}
                          title="Delete Player"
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
  </div>
</div>

<style>
  .player-manager-container {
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

  .mt-4 {
    margin-top: 20px;
  }

  .empty-state {
    padding: 60px 20px;
    text-align: center;
    color: var(--text-secondary);
  }

  /* Table Customizations */
  .table-input {
    padding: 6px 12px;
    font-size: 0.9rem;
  }

  .rating-input {
    width: 90px;
  }

  .player-name {
    font-weight: 600;
    color: var(--text-primary);
  }

  .player-rating {
    font-family: monospace;
    font-weight: bold;
    color: var(--accent);
  }

  /* Ranks */
  .rank-badge {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 4px;
    width: 28px;
    height: 28px;
    border-radius: 50%;
    font-weight: bold;
    font-size: 0.85rem;
  }

  .rank-1 {
    background: linear-gradient(135deg, #ffd700, #ffa500);
    color: #0b0f19;
    width: auto;
    padding: 0 10px;
    border-radius: 14px;
    box-shadow: 0 2px 10px rgba(255, 215, 0, 0.2);
  }

  .rank-2 {
    background: linear-gradient(135deg, #e6e8fa, #a9a9a9);
    color: #0b0f19;
  }

  .rank-3 {
    background: linear-gradient(135deg, #cd7f32, #8b4513);
    color: white;
  }

  .rank-other {
    background: rgba(255, 255, 255, 0.05);
    color: var(--text-secondary);
  }

  /* Alignment Helpers */
  .text-center {
    text-align: center;
  }

  .text-right {
    text-align: right;
  }

  /* Stat Helpers */
  .stat-wins {
    color: var(--success);
    font-weight: 600;
  }

  .stat-draws {
    color: var(--text-secondary);
  }

  .stat-losses {
    color: var(--error);
    font-weight: 600;
  }

  .stat-divider {
    color: rgba(255, 255, 255, 0.1);
    margin: 0 4px;
  }

  .winrate-badge {
    background: rgba(255, 255, 255, 0.04);
    border: 1px solid rgba(255, 255, 255, 0.06);
    padding: 2px 8px;
    border-radius: var(--radius-sm);
    font-size: 0.85rem;
    font-weight: 500;
    color: var(--text-secondary);
  }

  /* Action Icon Buttons */
  .action-buttons {
    display: inline-flex;
    gap: 8px;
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

  .btn-icon-primary:hover {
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

  @media (max-width: 900px) {
    .manager-grid {
      grid-template-columns: 1fr;
    }
    
    .form-card {
      position: static;
    }
  }
</style>
