<script>
  import { players } from '../stores.js';

  let name = '';
  let rating = '';
  let editingId = null;
  let editName = '';
  let editRating = '';

  function addPlayer() {
    if (!name.trim()) return;
    players.add({ name, rating });
    name = '';
    rating = '';
  }

  function startEdit(p) {
    editingId = p.id;
    editName = p.name;
    editRating = p.rating ?? '';
  }

  function saveEdit(id) {
    if (!editName.trim()) return;
    players.edit(id, { name: editName.trim(), rating: editRating ? Number(editRating) : null });
    editingId = null;
  }

  function cancelEdit() {
    editingId = null;
  }

  function removePlayer(id) {
    if (confirm('Remove this player?')) {
      players.remove(id);
    }
  }
</script>

<section class="panel">
  <h2>Player Management</h2>

  <form class="row" on:submit|preventDefault={addPlayer}>
    <input placeholder="Player name" bind:value={name} required />
    <input placeholder="Rating (optional)" type="number" bind:value={rating} />
    <button type="submit">Add Player</button>
  </form>

  {#if $players.length === 0}
    <p class="empty">No players yet. Add your first player above.</p>
  {:else}
    <table>
      <thead>
        <tr><th>Name</th><th>Rating</th><th></th></tr>
      </thead>
      <tbody>
        {#each $players as p (p.id)}
          <tr>
            {#if editingId === p.id}
              <td><input bind:value={editName} /></td>
              <td><input type="number" bind:value={editRating} /></td>
              <td class="actions">
                <button on:click={() => saveEdit(p.id)}>Save</button>
                <button class="secondary" on:click={cancelEdit}>Cancel</button>
              </td>
            {:else}
              <td>{p.name}</td>
              <td>{p.rating ?? '—'}</td>
              <td class="actions">
                <button class="secondary" on:click={() => startEdit(p)}>Edit</button>
                <button class="danger" on:click={() => removePlayer(p.id)}>Delete</button>
              </td>
            {/if}
          </tr>
        {/each}
      </tbody>
    </table>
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
  table { width: 100%; border-collapse: collapse; }
  th, td { text-align: left; padding: 0.5rem; border-bottom: 1px solid #eee; }
  .actions { display: flex; gap: 0.4rem; }
  .empty { color: #888; }
</style>
