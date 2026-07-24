<script>
  import TournamentForm from '../components/tournaments/TournamentForm.svelte';
  import TournamentList from '../components/tournaments/TournamentList.svelte';
  import PlayerSelector from '../components/tournaments/PlayerSelector.svelte';
  import {
    tournaments,
    addTournament,
    updateTournament,
    deleteTournament
  } from '../stores/tournamentStore.js';

  let selectedTournament = null;
  let registrationTournamentId = '';

  $: registrationTournament = $tournaments.find(function (tournament) {
    return String(tournament.id) === String(registrationTournamentId);
  });

  function handleSave(event) {
    const tournamentData = event.detail;

    if (selectedTournament === null) {
      addTournament(tournamentData);
    } else {
      updateTournament(tournamentData);
    }

    selectedTournament = null;
  }

  function handleEdit(event) {
    selectedTournament = event.detail;
    registrationTournamentId = event.detail.id;
  }

  function handleDelete(event) {
    const tournamentId = event.detail;

    if (confirm('Delete this tournament?')) {
      deleteTournament(tournamentId);

      if (selectedTournament?.id === tournamentId) {
        selectedTournament = null;
      }
    }
  }

  function handleSavePlayers(event) {
    updateTournament(event.detail);
    selectedTournament = event.detail;
    registrationTournamentId = event.detail.id;
  }
</script>

<section class="tournaments-page">
  <h1>Tournament Management</h1>

  <TournamentForm tournament={selectedTournament} on:save={handleSave} />

  <section class="registration-section">
    <h2>Register Players</h2>
    <label for="registration-tournament">Select Tournament</label>
    <select id="registration-tournament" bind:value={registrationTournamentId}>
      <option value="">Choose a tournament</option>
      {#each $tournaments as tournament (tournament.id)}
        <option value={tournament.id}>{tournament.name}</option>
      {/each}
    </select>

    {#if registrationTournament}
      <PlayerSelector
        tournament={registrationTournament}
        on:savePlayers={handleSavePlayers}
      />
    {/if}
  </section>

  {#if $tournaments.length === 0}
    <p class="registration-help">Create a tournament before registering players.</p>
  {/if}

  <div class="list-section">
    <TournamentList
      tournaments={$tournaments}
      on:edit={handleEdit}
      on:delete={handleDelete}
    />
  </div>
</section>

<style>
  .tournaments-page {
    max-width: 900px;
    margin: 0 auto;
    padding: 24px;
  }

  h1 {
    margin-bottom: 24px;
  }

  .list-section {
    margin-top: 24px;
  }

  .registration-section {
    display: flex;
    flex-direction: column;
    gap: 8px;
    max-width: 420px;
    margin-top: 24px;
  }

  .registration-section h2 {
    margin: 0;
    font-size: 1.2rem;
  }

  select {
    padding: 9px;
    border: 1px solid #9ca3af;
    border-radius: 4px;
  }

  .registration-help {
    color: #6b7280;
  }
</style>
