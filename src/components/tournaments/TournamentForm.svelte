<script>
  import { createEventDispatcher } from 'svelte';

  export let tournament = null;

  const dispatch = createEventDispatcher();

  let tournamentName = '';
  let tournamentDate = '';
  let tournamentLocation = '';

  $: if (tournament) {
    tournamentName = tournament.name ?? '';
    tournamentDate = tournament.date ?? '';
    tournamentLocation = tournament.location ?? '';
  }

  function saveTournament() {
    if (
      tournamentName.trim() === '' ||
      tournamentDate === '' ||
      tournamentLocation.trim() === ''
    ) {
      alert('Please fill in all tournament fields.');
      return;
    }

    const tournamentData = {
      name: tournamentName.trim(),
      date: tournamentDate,
      location: tournamentLocation.trim()
    };

    if (tournament?.id) {
      tournamentData.id = tournament.id;
      tournamentData.players = tournament.players;
    }

    dispatch('save', tournamentData);
  }

  function clearForm() {
    tournamentName = '';
    tournamentDate = '';
    tournamentLocation = '';
  }
</script>

<form on:submit|preventDefault={saveTournament}>
  <div class="form-group">
    <label for="tournament-name">Tournament Name</label>
    <input id="tournament-name" type="text" bind:value={tournamentName} required />
  </div>

  <div class="form-group">
    <label for="tournament-date">Tournament Date</label>
    <input id="tournament-date" type="date" bind:value={tournamentDate} required />
  </div>

  <div class="form-group">
    <label for="tournament-location">Tournament Location</label>
    <input id="tournament-location" type="text" bind:value={tournamentLocation} required />
  </div>

  <div class="form-actions">
    <button type="submit">Save Tournament</button>
    <button type="button" on:click={clearForm}>Clear</button>
  </div>
</form>

<style>
  form {
    max-width: 420px;
    padding: 20px;
    border: 1px solid #d1d5db;
    border-radius: 8px;
    background: white;
  }

  .form-group {
    display: flex;
    flex-direction: column;
    gap: 6px;
    margin-bottom: 16px;
  }

  input {
    padding: 9px;
    border: 1px solid #9ca3af;
    border-radius: 4px;
  }

  .form-actions {
    display: flex;
    gap: 10px;
  }

  button {
    padding: 9px 14px;
    border: 0;
    border-radius: 4px;
    cursor: pointer;
  }

  button[type='submit'] {
    color: white;
    background: #2563eb;
  }

  button[type='button'] {
    background: #e5e7eb;
  }
</style>
