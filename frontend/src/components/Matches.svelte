<script>
    import { onMount } from "svelte";
    import { getTournaments } from "../api/tournamentApi.js";
    import {
        generateMatches,
        getMatches,
        playTournament
    } from "../api/matchApi.js";

    let tournaments = [];
    let matches = [];
    let selectedTournament = "";

    async function loadData() {
        tournaments = await getTournaments();
        matches = await getMatches();
    }

    async function generate() {
        if (!selectedTournament) {
            alert("Please select a tournament");
            return;
        }

        try {
            const result = await generateMatches(selectedTournament);
            await loadData();
            alert(result.message || "Matches generated successfully");
        } catch (err) {
            alert("Error generating matches");
            console.error(err);
        }
    }

    async function play() {
        if (!selectedTournament) {
            alert("Please select a tournament");
            return;
        }

        try {
            const result = await playTournament(selectedTournament);
            alert(result.message || "Tournament played successfully");
            await loadData();
        } catch (err) {
            alert("Error playing tournament");
            console.error(err);
        }
    }

    onMount(loadData);
</script>

<h2>Generate Matches</h2>

<div class="controls">
    <select bind:value={selectedTournament}>
        <option value="">Select Tournament</option>

        {#each tournaments as tournament}
            <option value={tournament.id}>
                {tournament.name}
            </option>
        {/each}
    </select>

    <button on:click={generate}>
        Generate Matches
    </button>

    <button on:click={play}>
        Play Tournament
    </button>
</div>

<table>
    <thead>
        <tr>
            <th>Player 1</th>
            <th>Player 2</th>
            <th>Winner</th>
        </tr>
    </thead>

    <tbody>
        {#if matches.length === 0}
            <tr>
                <td colspan="4">No matches found.</td>
            </tr>
        {:else}
            {#each matches as match}
                <tr>
                    <td>{match.player1_name}</td>
                    <td>{match.player2_name}</td>
                    <td>{match.winner_name || "Pending"}</td>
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

.controls{
    display:flex;
    justify-content:center;
    gap:15px;
    margin:20px;
    flex-wrap:wrap;
}

select{
    padding:10px;
    width:220px;
}

button{
    padding:10px 20px;
    cursor:pointer;
}

table{
    width:100%;
    border-collapse:collapse;
    margin-top:20px;
}

th,
td{
    border:1px solid #ccc;
    padding:12px;
    text-align:center;
}

th{
    background:#333;
    color:white;
}
</style>