<script>
  import { onMount, createEventDispatcher } from 'svelte';
  import {
    getTournaments,
    addTournament,
    updateTournament,
    deleteTournament,
    getPlayerCount
  } from './db.js';

  const dispatch = createEventDispatcher();

  let tournaments = [];
  let name = '';
  let date = '';
  let editingId = null;
  let message = '';

  async function refresh() {
    try {
      message = '';
      const list = await getTournaments();
      tournaments = await Promise.all(
        list.map(async (t) => ({
          ...t,
          playerCount: await getPlayerCount(t.id)
        }))
      );
    } catch (err) {
      message = err.message;
    }
  }

  onMount(refresh);

  async function save() {
    if (!name.trim()) {
      message = 'Tournament name is required.';
      return;
    }
    try {
      if (editingId) {
        await updateTournament(editingId, name, date);
      } else {
        await addTournament(name, date);
      }
      name = '';
      date = '';
      editingId = null;
      await refresh();
    } catch (err) {
      message = err.message;
    }
  }

  function edit(tournament) {
    editingId = tournament.id;
    name = tournament.name;
    date = tournament.date || '';
  }

  function cancel() {
    editingId = null;
    name = '';
    date = '';
  }

  async function remove(id) {
    if (!confirm('Are you sure you want to delete this tournament?')) return;
    try {
      await deleteTournament(id);
      await refresh();
    } catch (err) {
      message = err.message;
    }
  }

  function manage(tournament) {
    dispatch('manage', tournament);
  }
</script>

<div class="card">
  <h2>{editingId ? 'Edit Tournament' : 'Create Tournament'}</h2>
  {#if message}<p class="error">{message}</p>{/if}
  <form on:submit|preventDefault={save}>
    <input type="text" bind:value={name} placeholder="Tournament name" required />
    <input type="date" bind:value={date} />
    <button type="submit" class="primary">{editingId ? 'Update' : 'Create'}</button>
    {#if editingId}
      <button type="button" class="secondary" on:click={cancel}>Cancel</button>
    {/if}
  </form>
</div>

<div class="card">
  <h2>Tournaments</h2>
  {#if tournaments.length === 0}
    <p>No tournaments yet. Create one to get started.</p>
  {:else}
    <table>
      <thead>
        <tr>
          <th>Name</th>
          <th>Date</th>
          <th>Status</th>
          <th>Players</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        {#each tournaments as tournament (tournament.id)}
          <tr>
            <td>{tournament.name}</td>
            <td>{tournament.date || '-'}</td>
            <td class="status {tournament.status}">{tournament.status}</td>
            <td>{tournament.playerCount}</td>
            <td>
              <button class="primary" on:click={() => manage(tournament)}>Manage</button>
              <button class="secondary" on:click={() => edit(tournament)}>Edit</button>
              <button class="danger" on:click={() => remove(tournament.id)}>Delete</button>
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
  .status {
    text-transform: capitalize;
    font-weight: 600;
  }
  .status.pending { color: #7f8c8d; }
  .status.completed { color: #27ae60; }
  button {
    margin-right: 0.25rem;
  }
</style>
