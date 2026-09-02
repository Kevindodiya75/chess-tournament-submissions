<script>
  export let isOpen = false;
  export let player = null; // null for Create, object for Edit
  export let onClose;
  export let onSave;

  let name = '';
  let fideRating = '';
  let errorMsg = '';

  $: if (player) {
    name = player.name || '';
    fideRating = player.fideRating || '';
  } else {
    name = '';
    fideRating = '';
  }

  async function handleSubmit() {
    if (!name.trim()) {
      errorMsg = 'Player name is required.';
      return;
    }
    errorMsg = '';
    try {
      await onSave({ name: name.trim(), fideRating: fideRating ? Number(fideRating) : null });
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
        <h3>{player ? 'Edit Player' : 'Register New Player'}</h3>
        <button class="close-btn" on:click={onClose}>&times;</button>
      </header>
      <form class="modal-body" on:submit|preventDefault={handleSubmit}>
        {#if errorMsg}
          <div class="error-banner">{errorMsg}</div>
        {/if}
        <div class="form-group">
          <label for="name">Player Name *</label>
          <input 
            id="name" 
            type="text" 
            class="input-field" 
            placeholder="e.g. Magnus Carlsen" 
            bind:value={name} 
            required 
          />
        </div>

        <div class="form-group">
          <label for="rating">FIDE Rating (Optional)</label>
          <input 
            id="rating" 
            type="number" 
            min="0" 
            max="4000" 
            class="input-field" 
            placeholder="e.g. 2832" 
            bind:value={fideRating} 
          />
        </div>

        <div class="modal-footer">
          <button type="button" class="btn-secondary" on:click={onClose}>Cancel</button>
          <button type="submit" class="btn-primary">{player ? 'Save Changes' : 'Register Player'}</button>
        </div>
      </form>
    </div>
  </div>
{/if}

<style>
  .modal-backdrop {
    position: fixed;
    top: 0; left: 0; width: 100vw; height: 100vh;
    background-color: rgba(0, 0, 0, 0.75);
    backdrop-filter: blur(4px);
    display: flex; justify-content: center; align-items: center;
    z-index: 1000; padding: 1rem;
  }
  .modal-card {
    background-color: var(--bg-card);
    border: 1px solid var(--border-color);
    border-radius: var(--radius-lg);
    width: 100%; max-width: 480px;
    box-shadow: var(--shadow-lg);
    overflow: hidden;
  }
  .modal-header {
    display: flex; justify-content: space-between; align-items: center;
    padding: 1rem 1.25rem; background-color: var(--bg-surface);
    border-bottom: 1px solid var(--border-color);
  }
  .modal-header h3 { font-size: 1.15rem; color: var(--accent-gold); }
  .close-btn { background: transparent; color: var(--text-muted); font-size: 1.5rem; }
  .modal-body { padding: 1.25rem; display: flex; flex-direction: column; gap: 1rem; }
  .form-group { display: flex; flex-direction: column; gap: 0.4rem; }
  .form-group label { font-size: 0.85rem; color: var(--text-muted); font-weight: 500; }
  .modal-footer { display: flex; justify-content: flex-end; gap: 0.75rem; margin-top: 0.5rem; }
  .error-banner {
    background-color: rgba(244, 63, 94, 0.15);
    border: 1px solid var(--accent-rose);
    color: var(--accent-rose);
    padding: 0.6rem 0.8rem; border-radius: var(--radius-sm);
    font-size: 0.85rem;
  }
</style>
