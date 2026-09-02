<script>
  import { db } from '../../db/database.js';
  import { playerStore } from '../../stores/playerStore.js';
  import { tournamentStore } from '../../stores/tournamentStore.js';

  export let isOpen = false;
  export let tournament = null;
  export let onClose;

  let enrolledPlayerIds = new Set();
  let loading = true;
  let errorMsg = '';

  $: if (isOpen && tournament) {
    loadEnrolledPlayers();
  }

  async function loadEnrolledPlayers() {
    loading = true;
    const assignments = await db.tournament_players
      .where('tournamentId')
      .equals(tournament.id)
      .toArray();
    enrolledPlayerIds = new Set(assignments.map(a => a.playerId));
    loading = false;
  }

  async function togglePlayer(playerId) {
    if (tournament.status !== 'Draft') {
      errorMsg = 'Cannot add or remove players from an active or completed tournament.';
      return;
    }
    errorMsg = '';
    try {
      if (enrolledPlayerIds.has(playerId)) {
        await tournamentStore.removePlayerFromTournament(tournament.id, playerId);
        enrolledPlayerIds.delete(playerId);
      } else {
        await tournamentStore.addPlayerToTournament(tournament.id, playerId);
        enrolledPlayerIds.add(playerId);
      }
      enrolledPlayerIds = new Set(enrolledPlayerIds);
    } catch (err) {
      errorMsg = err.message;
    }
  }
</script>

{#if isOpen}
  <div class="modal-backdrop" on:click={onClose}>
    <div class="modal-card" on:click|stopPropagation>
      <header class="modal-header">
        <div>
          <h3>Register Players for Tournament</h3>
          <span class="sub-name">{tournament?.name}</span>
        </div>
        <button class="close-btn" on:click={onClose}>&times;</button>
      </header>

      <div class="modal-body">
        {#if errorMsg}
          <div class="error-banner">{errorMsg}</div>
        {/if}

        <div class="status-callout">
          <div class="count-badge {enrolledPlayerIds.size >= 4 ? 'valid' : 'invalid'}">
            {enrolledPlayerIds.size} Players Selected (Min. 4 Required)
          </div>
          {#if enrolledPlayerIds.size < 4}
            <p class="warning-text">⚠️ Select at least {4 - enrolledPlayerIds.size} more player(s) to start tournament.</p>
          {/if}
        </div>

        {#if loading}
          <div class="loading-state">Loading players...</div>
        {:else if $playerStore.length === 0}
          <div class="empty-state">
            <p>No registered players available.</p>
            <p class="small">Please register players in the <strong>Players</strong> tab first.</p>
          </div>
        {:else}
          <div class="player-checklist">
            {#each $playerStore as player (player.id)}
              <div 
                class="player-item {enrolledPlayerIds.has(player.id) ? 'selected' : ''}" 
                on:click={() => togglePlayer(player.id)}
              >
                <div class="player-info">
                  <span class="checkbox">{enrolledPlayerIds.has(player.id) ? '☑' : '☐'}</span>
                  <span class="player-name">{player.name}</span>
                </div>
                <div class="player-meta">
                  {#if player.fideRating}
                    <span class="rating">⚡ {player.fideRating}</span>
                  {:else}
                    <span class="unrated">Unrated</span>
                  {/if}
                </div>
              </div>
            {/each}
          </div>
        {/if}
      </div>

      <footer class="modal-footer">
        <button class="btn-primary" on:click={onClose}>Done</button>
      </footer>
    </div>
  </div>
{/if}

<style>
  .modal-backdrop {
    position: fixed; top: 0; left: 0; width: 100vw; height: 100vh;
    background-color: rgba(0, 0, 0, 0.75); backdrop-filter: blur(4px);
    display: flex; justify-content: center; align-items: center; z-index: 1000; padding: 1rem;
  }
  .modal-card {
    background-color: var(--bg-card); border: 1px solid var(--border-color);
    border-radius: var(--radius-lg); width: 100%; max-width: 520px; box-shadow: var(--shadow-lg); overflow: hidden;
  }
  .modal-header {
    display: flex; justify-content: space-between; align-items: center;
    padding: 1rem 1.25rem; background-color: var(--bg-surface); border-bottom: 1px solid var(--border-color);
  }
  .modal-header h3 { font-size: 1.15rem; color: var(--accent-gold); }
  .sub-name { font-size: 0.85rem; color: var(--text-muted); }
  .close-btn { background: transparent; color: var(--text-muted); font-size: 1.5rem; }
  .modal-body { padding: 1.25rem; display: flex; flex-direction: column; gap: 1rem; max-height: 60vh; overflow-y: auto; }
  .status-callout {
    background-color: var(--bg-surface); padding: 0.75rem; border-radius: var(--radius-md);
    border: 1px solid var(--border-color); display: flex; flex-direction: column; gap: 0.25rem;
  }
  .count-badge { font-weight: 700; font-size: 0.9rem; }
  .count-badge.valid { color: var(--accent-emerald); }
  .count-badge.invalid { color: var(--accent-gold); }
  .warning-text { font-size: 0.8rem; color: var(--accent-gold); }

  .player-checklist { display: flex; flex-direction: column; gap: 0.5rem; }
  .player-item {
    display: flex; justify-content: space-between; align-items: center;
    padding: 0.75rem 1rem; background-color: var(--bg-surface);
    border: 1px solid var(--border-color); border-radius: var(--radius-md);
    cursor: pointer; transition: all 0.2s ease;
  }
  .player-item:hover { background-color: var(--bg-surface-hover); }
  .player-item.selected { border-color: var(--accent-gold); background-color: rgba(234, 179, 8, 0.08); }
  .checkbox { font-size: 1.2rem; color: var(--accent-gold); margin-right: 0.5rem; }
  .player-name { font-weight: 600; font-size: 0.95rem; }
  .rating { font-size: 0.85rem; color: var(--accent-gold); font-weight: 600; }
  .unrated { font-size: 0.85rem; color: var(--text-muted); font-style: italic; }
  .modal-footer { padding: 1rem 1.25rem; background-color: var(--bg-surface); border-top: 1px solid var(--border-color); display: flex; justify-content: flex-end; }
  .error-banner { background-color: rgba(244, 63, 94, 0.15); border: 1px solid var(--accent-rose); color: var(--accent-rose); padding: 0.6rem 0.8rem; border-radius: var(--radius-sm); font-size: 0.85rem; }
</style>
