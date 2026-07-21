<script>
  export let players = [];
  export let onAddPlayer;
  export let onDeletePlayer;

  let name = '';
  let rating = 1500;

  function handleAdd() {
    if (!name.trim()) return;
    onAddPlayer(name, rating);
    name = '';
    rating = 1500;
  }
</script>

<div class="card">
  <h2>👥 Player Management (CRUD)</h2>
  <div class="form-row">
    <input type="text" placeholder="Player Name (e.g., Magnus)" bind:value={name} />
    <input type="number" placeholder="Rating" bind:value={rating} />
    <button on:click={handleAdd}>Add Player</button>
  </div>

  <table>
    <thead>
      <tr><th>Player Name</th><th>Rating</th><th>Action</th></tr>
    </thead>
    <tbody>
      {#each players as p (p.id)}
        <tr>
          <td><strong>{p.name}</strong></td>
          <td>{p.rating}</td>
          <td>
            <button class="danger" on:click={() => onDeletePlayer(p.id)}>Delete</button>
          </td>
        </tr>
      {/each}
    </tbody>
  </table>
</div>

<style>
  .card { background: #1e293b; padding: 20px; border-radius: 10px; margin-bottom: 20px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
  .form-row { display: flex; gap: 10px; margin-bottom: 15px; }
  input { background: #0f172a; border: 1px solid #334155; color: white; padding: 10px; border-radius: 6px; flex: 1; }
  button { background: #2563eb; color: white; border: none; padding: 10px 16px; border-radius: 6px; cursor: pointer; font-weight: bold; }
  button.danger { background: #dc2626; }
  table { width: 100%; border-collapse: collapse; text-align: left; }
  th, td { padding: 12px; border-bottom: 1px solid #334155; }
</style>