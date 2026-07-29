<script>
    import { onMount } from "svelte";
    import { getTournaments } from "../api/tournamentApi.js";
    import { getRankings } from "../api/rankingApi.js";

    let tournaments = [];
    let selectedTournament = "";
    let ranking = null;

    onMount(async () => {
        tournaments = await getTournaments();
    });

    async function loadRanking() {
        if (!selectedTournament) {
            alert("Please select a tournament");
            return;
        }

        ranking = await getRankings(selectedTournament);
    }
</script>

<h2>Tournament Rankings</h2>

<div class="controls">
    <select bind:value={selectedTournament}>
        <option value="">Select Tournament</option>

        {#each tournaments as tournament}
            <option value={tournament.id}>
                {tournament.name}
            </option>
        {/each}
    </select>

    <button on:click={loadRanking}>
        View Rankings
    </button>
</div>

{#if ranking}
<table>
    <thead>
        <tr>
            <th>Rank</th>
            <th>Player</th>
            <th>Wins</th>
        </tr>
    </thead>

    <tbody>
        <tr>
            <td>🥇 1st</td>
            <td>{ranking.first.name}</td>
            <td>{ranking.first.wins}</td>
        </tr>

        <tr>
            <td>🥈 2nd</td>
            <td>{ranking.second.name}</td>
            <td>{ranking.second.wins}</td>
        </tr>

        <tr>
            <td>🥉 3rd</td>
            <td>{ranking.third.name}</td>
            <td>{ranking.third.wins}</td>
        </tr>
    </tbody>
</table>
{/if}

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
}

select{
    padding:10px;
}

button{
    padding:10px 18px;
    cursor:pointer;
}

table{
    width:60%;
    margin:auto;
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