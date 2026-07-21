<script>
  import { tournaments, players } from '../stores.js';

  export let onOpenTournament;

  let name = '';
  let date = '';
  let editingId = null;
  let editName = '';
  let editDate = '';

  function addTournament() {
    if (!name.trim()) return;
    tournaments.add({ name, date });
    name = '';
    date = '';
  }

  function startEdit(t) {
    editingId = t.id;
    editName = t.name;
    editDate = t.date;
  }

  function saveEdit(id) {
    if (!editName.trim()) return;
    tournaments.edit(id, { name: editName.trim(), date: editDate });
    editingId = null;
  }

  function cancelEdit() {
    editingId = null;
  }

  function removeTournament(id) {
    if (confirm('Delete this tournament? This cannot be undone.')) {
      tournaments.remove(id);
    }
  }

  function playerName(id) {
    const p = $players.find(pl => pl.id === id);
    return p ? p.name : 'Unknown';
  }
</script>

<section class="panel">
  <h2>Tournament Management</h2>

  <form class="row" on:submit|preventDefault={addTournament}>
    <input placeholder="Tournament name" bind:value={name} required />
    <input type="date" bind:value={date} />
    <button type="submit">Create Tournament</button>
  </form>

  {#if $tournaments.length === 0}
    <p class="empty">No tournaments yet. Create your first tournament above.</p>
  {:else}
    <div class="list">
      {#each $tournaments as t (t.id)}
        <div class="card">
          {#if editingId === t.id}
            <input bind:value={editName} />
            <input type="date" bind:value={editDate} />
            <div class="actions">
              <button on:click={() => saveEdit(t.id)}>Save</button>
              <button class="secondary" on:click={cancelEdit}>Cancel</button>
            </div>
          {:else}
            <div class="card-header">
              <div>
                <strong>{t.name}</strong>
                <span class="badge status-{t.status}">{t.status}</span>
                <div class="meta">{t.date || 'No date set'} · {t.playerIds.length} players</div>
              </div>
              <div class="actions">
                <button on:click={() => onOpenTournament(t.id)}>Open</button>
                <button class="secondary" on:click={() => startEdit(t)}>Edit</button>
                <button class="danger" on:click={() => removeTournament(t.id)}>Delete</button>
              </div>
            </div>
          {/if}
        </div>
      {/each}
    </div>
  {/if}
</section>

<style>
  .panel { background: white; border-radius: 12px; padding: 1.5rem; box-shadow: 0 1px 3px rgba(0,0,0,0.08); }
  h2 { margin-top: 0; }
  .row { display: flex; gap: 0.5rem; margin-bottom: 1rem; flex-wrap: wrap; }
  input { padding: 0.5rem; border: 1px solid #ccc; border-radius: 6px; flex: 1; min-width: 120px; }
  button { padding: 0.5rem 1rem; border: none; border-radius: 6px; background: #2E5395; color: white; cursor: pointer; }
  button.secondary { background: #6c757d; }
  button.danger { background: #c0392b; }
  .list { display: flex; flex-direction: column; gap: 0.75rem; }
  .card { border: 1px solid #eee; border-radius: 8px; padding: 1rem; }
  .card-header { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 0.5rem; }
  .meta { color: #888; font-size: 0.85rem; margin-top: 0.25rem; }
  .actions { display: flex; gap: 0.4rem; flex-wrap: wrap; }
  .badge { font-size: 0.7rem; padding: 0.15rem 0.5rem; border-radius: 999px; margin-left: 0.5rem; background: #eee; text-transform: uppercase; }
  .status-ongoing { background: #fff3cd; }
  .status-completed { background: #d4edda; }
  .empty { color: #888; }
</style>
