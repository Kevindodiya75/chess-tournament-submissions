<script>
  import { onMount } from 'svelte';
  import { getPlayers, addPlayer, updatePlayer, deletePlayer } from './db.js';

  let players = [];
  let name = '';
  let rating = 1500;
  let editingId = null;
  let message = '';

  async function refresh() {
    try {
      message = '';
      players = await getPlayers();
    } catch (err) {
      message = err.message;
    }
  }

  onMount(refresh);

  async function save() {
    if (!name.trim()) {
      message = 'Player name is required.';
      return;
    }
    try {
      if (editingId) {
        await updatePlayer(editingId, name, rating);
      } else {
        await addPlayer(name, rating);
      }
      name = '';
      rating = 1500;
      editingId = null;
      await refresh();
    } catch (err) {
      message = err.message;
    }
  }

  function edit(player) {
    editingId = player.id;
    name = player.name;
    rating = player.rating || 1500;
  }

  function cancel() {
    editingId = null;
    name = '';
    rating = 1500;
  }

  async function remove(id) {
    if (!confirm('Are you sure you want to delete this player?')) return;
    try {
      await deletePlayer(id);
      await refresh();
    } catch (err) {
      message = err.message;
    }
  }
</script>

<div class="card">
  <h2>{editingId ? 'Edit Player' : 'Add Player'}</h2>
  {#if message}<p class="error">{message}</p>{/if}
  <form on:submit|preventDefault={save}>
    <input type="text" bind:value={name} placeholder="Player name" required />
    <input type="number" bind:value={rating} placeholder="Rating" min="0" />
    <button type="submit" class="primary">{editingId ? 'Update' : 'Add'}</button>
    {#if editingId}
      <button type="button" class="secondary" on:click={cancel}>Cancel</button>
    {/if}
  </form>
</div>

<div class="card">
  <h2>Players</h2>
  {#if players.length === 0}
    <p>No players yet. Add a player to get started.</p>
  {:else}
    <table>
      <thead>
        <tr>
          <th>Name</th>
          <th>Rating</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        {#each players as player (player.id)}
          <tr>
            <td>{player.name}</td>
            <td>{player.rating}</td>
            <td>
              <button class="secondary" on:click={() => edit(player)}>Edit</button>
              <button class="danger" on:click={() => remove(player.id)}>Delete</button>
            </td>
          </tr>
        {/each}
      </tbody>
    </table>
  {/if}
</div>

<style>
  form {
    display: flex;
    gap: 0.5rem;
    flex-wrap: wrap;
    align-items: center;
  }
  .error {
    color: #c0392b;
    margin-top: 0;
  }
  button {
    margin-right: 0.25rem;
  }
</style>
