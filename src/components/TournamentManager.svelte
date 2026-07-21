<script>
  export let tournaments = [];
  export let players = [];
  export let onCreateTournament;
  export let selectedId;
  export let onSelectTournament;

  let tName = '';

  function handleCreate() {
    if (!tName.trim()) return;
    onCreateTournament(tName);
    tName = '';
  }
</script>

<div class="card">
  <h2>🏆 Tournament Management</h2>
  <div class="form-row">
    <input type="text" placeholder="Tournament Name (e.g., World Cup)" bind:value={tName} />
    <button on:click={handleCreate}>Create Tournament</button>
  </div>

  <h3>Active Tournaments</h3>
  <div class="tournament-list">
    {#each tournaments as t (t.id)}
      <div class="t-item" class:active={selectedId === t.id} on:click={() => onSelectTournament(t.id)}>
        <div>
          <strong>{t.name}</strong>
          <span class="status">Status: {t.status}</span>
        </div>
        <span class="count">{t.playerIds.length} Players Enrolled</span>
      </div>
    {/each}
  </div>
</div>

<style>
  .card { background: #1e293b; padding: 20px; border-radius: 10px; margin-bottom: 20px; }
  .form-row { display: flex; gap: 10px; margin-bottom: 15px; }
  input { background: #0f172a; border: 1px solid #334155; color: white; padding: 10px; border-radius: 6px; flex: 1; }
  button { background: #10b981; color: white; border: none; padding: 10px 16px; border-radius: 6px; cursor: pointer; font-weight: bold; }
  .tournament-list { display: flex; flex-direction: column; gap: 8px; }
  .t-item { background: #0f172a; padding: 12px; border-radius: 6px; border: 1px solid #334155; cursor: pointer; display: flex; justify-content: space-between; align-items: center; }
  .t-item.active { border-color: #38bdf8; background: #111827; }
  .status { font-size: 0.85rem; color: #94a3b8; margin-left: 10px; }
  .count { font-size: 0.85rem; color: #38bdf8; }
</style>