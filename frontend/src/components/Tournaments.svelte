<script>
    import { onMount } from "svelte";
    import {
        getTournaments,
        addTournament,
        deleteTournament
    } from "../api/tournamentApi.js";

    let tournaments = [];

    let name = "";
    let location = "";
    let date = "";

    async function loadTournaments() {
        tournaments = await getTournaments();
    }

    async function createTournament() {
        if (!name || !location || !date) {
            alert("Please fill all fields");
            return;
        }

        await addTournament({
            name,
            location,
            date
        });

        name = "";
        location = "";
        date = "";

        await loadTournaments();
    }

    async function removeTournament(id) {
        if (confirm("Delete this tournament?")) {
            await deleteTournament(id);
            await loadTournaments();
        }
    }

    onMount(loadTournaments);
</script>

<h2>Tournaments</h2>

<div class="form">
    <input bind:value={name} placeholder="Tournament Name" />
    <input bind:value={location} placeholder="Location" />
    <input bind:value={date} type="date" />

    <button on:click={createTournament}>
        Add Tournament
    </button>
</div>

<table>
    <thead>
        <tr>
            <th>Name</th>
            <th>Location</th>
            <th>Date</th>
            <th>Action</th>
        </tr>
    </thead>

    <tbody>
        {#if tournaments.length === 0}
            <tr>
                <td colspan="4">No tournaments found.</td>
            </tr>
        {:else}
            {#each tournaments as tournament}
                <tr>
                    <td>{tournament.name}</td>
                    <td>{tournament.location}</td>
                    <td>{tournament.date}</td>
                    <td>
                        <button on:click={() => removeTournament(tournament.id)}>
                            Delete
                        </button>
                    </td>
                </tr>
            {/each}
        {/if}
    </tbody>
</table>

<style>
h2{
    text-align:center;
    margin:20px 0;
}

.form{
    display:flex;
    gap:10px;
    justify-content:center;
    flex-wrap:wrap;
    margin-bottom:20px;
}

input{
    padding:10px;
    width:180px;
}

button{
    padding:10px 18px;
    cursor:pointer;
}

table{
    width:100%;
    border-collapse:collapse;
}

th,td{
    border:1px solid #ccc;
    padding:12px;
    text-align:center;
}

th{
    background:#333;
    color:white;
}
</style>