<script>
  export let isOpen = false;
  export let tournament = null;
  export let onClose;
  export let onSave;

  let name = '';
  let date = '';
  let totalRounds = 3;
  let errorMsg = '';

  $: if (tournament) {
    name = tournament.name || '';
    date = tournament.date || '';
    totalRounds = tournament.totalRounds || 3;
  } else {
    name = '';
    date = new Date().toISOString().split('T')[0];
    totalRounds = 3;
  }

  async function handleSubmit() {
    if (!name.trim()) {
      errorMsg = 'Tournament name is required.';
      return;
    }
    errorMsg = '';
    try {
      await onSave({ name: name.trim(), date, totalRounds: Number(totalRounds) });
      onClose();
    } catch (err) {
      errorMsg = err.message;
    }
  }
</script>

{#if isOpen}
  <div class="modal-backdrop" on:click={onClose}>
    <div class="modal-card" on:click|stopPropagation>
      <header class="modal-header">
        <h3>{tournament ? 'Edit Tournament' : 'Create New Tournament'}</h3>
        <button class="close-btn" on:click={onClose}>&times;</button>
      </header>
      <form class="modal-body" on:submit|preventDefault={handleSubmit}>
        {#if errorMsg}
          <div class="error-banner">{errorMsg}</div>
        {/if}
        <div class="form-group">
          <label for="tname">Tournament Name *</label>
          <input 
            id="tname" 
            type="text" 
            class="input-field" 
            placeholder="e.g. World Chess Championship 2026" 
            bind:value={name} 
            required 
          />
        </div>

        <div class="form-group">
          <label for="tdate">Tournament Date</label>
          <input 
            id="tdate" 
            type="date" 
            class="input-field" 
            bind:value={date} 
          />
        </div>

        <div class="form-group">
          <label for="rounds">Number of Rounds</label>
          <select id="rounds" class="input-field" bind:value={totalRounds}>
            <option value={3}>3 Rounds</option>
            <option value={5}>5 Rounds</option>
            <option value={7}>7 Rounds</option>
          </select>
        </div>

        <div class="modal-footer">
          <button type="button" class="btn-secondary" on:click={onClose}>Cancel</button>
          <button type="submit" class="btn-primary">{tournament ? 'Save Changes' : 'Create Tournament'}</button>
        </div>
      </form>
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
    border-radius: var(--radius-lg); width: 100%; max-width: 480px; box-shadow: var(--shadow-lg); overflow: hidden;
  }
  .modal-header {
    display: flex; justify-content: space-between; align-items: center;
    padding: 1rem 1.25rem; background-color: var(--bg-surface); border-bottom: 1px solid var(--border-color);
  }
  .modal-header h3 { font-size: 1.15rem; color: var(--accent-gold); }
  .close-btn { background: transparent; color: var(--text-muted); font-size: 1.5rem; }
  .modal-body { padding: 1.25rem; display: flex; flex-direction: column; gap: 1rem; }
  .form-group { display: flex; flex-direction: column; gap: 0.4rem; }
  .form-group label { font-size: 0.85rem; color: var(--text-muted); font-weight: 500; }
  .modal-footer { display: flex; justify-content: flex-end; gap: 0.75rem; margin-top: 0.5rem; }
  .error-banner {
    background-color: rgba(244, 63, 94, 0.15); border: 1px solid var(--accent-rose);
    color: var(--accent-rose); padding: 0.6rem 0.8rem; border-radius: var(--radius-sm); font-size: 0.85rem;
  }
</style>
