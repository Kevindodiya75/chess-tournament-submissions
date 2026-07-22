<script>
  import { onMount } from "svelte";
  import {
    getTournaments,
    addTournament,
    deleteTournament
  } from "../services/tournamentService";

  let tournaments = [];

  let tournament = {
    name: "",
    location: "",
    date: ""
  };

  async function loadTournaments() {
    tournaments = await getTournaments();
  }

  async function saveTournament() {
    if (!tournament.name.trim()) {
      alert("Tournament name is required");
      return;
    }

    await addTournament(tournament);

    tournament = {
      name: "",
      location: "",
      date: ""
    };

    loadTournaments();
  }

  async function removeTournament(id) {
    await deleteTournament(id);
    loadTournaments();
  }

  onMount(loadTournaments);
</script>

<h1>Tournaments</h1>

<div class="form">
  <input bind:value={tournament.name} placeholder="Tournament Name" />
  <input bind:value={tournament.location} placeholder="Location" />
  <input bind:value={tournament.date} type="date" />

  <button on:click={saveTournament}>
    Add Tournament
  </button>
</div>

<hr>

<table>
  <thead>
    <tr>
      <th>ID</th>
      <th>Name</th>
      <th>Location</th>
      <th>Date</th>
      <th>Action</th>
    </tr>
  </thead>

  <tbody>
    {#each tournaments as t}
      <tr>
        <td>{t.id}</td>
        <td>{t.name}</td>
        <td>{t.location}</td>
        <td>{t.date}</td>
        <td>
          <button on:click={() => removeTournament(t.id)}>
            Delete
          </button>
        </td>
      </tr>
    {/each}
  </tbody>
</table>

<style>
  .form {
    display: flex;
    gap: 10px;
    margin-bottom: 20px;
    flex-wrap: wrap;
  }

  input {
    padding: 8px;
  }

  button {
    padding: 8px 16px;
    cursor: pointer;
  }

  table {
    width: 100%;
    border-collapse: collapse;
  }

  th,
  td {
    border: 1px solid #ccc;
    padding: 10px;
    text-align: left;
  }
</style>