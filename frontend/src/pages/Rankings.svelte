<script>
  import { onMount } from "svelte";
  import { getTournaments } from "../services/tournamentService";

  let tournaments = [];
  let selectedTournament = "";
  let rankings = [];


  async function loadTournaments() {

    tournaments = await getTournaments();

  }



  async function loadRankings() {

    if (!selectedTournament) return;


    const response = await fetch(
      `http://localhost:5000/rankings/${selectedTournament}`
    );


    rankings = await response.json();

  }



  onMount(loadTournaments);

</script>


<h1>🏆 Final Rankings</h1>


<select 
bind:value={selectedTournament}
on:change={loadRankings}
>

<option value="">
Select Tournament
</option>


{#each tournaments as tournament}

<option value={tournament.id}>
{tournament.name}
</option>

{/each}

</select>



{#if rankings.length > 0}

<table>

<thead>

<tr>
<th>Position</th>
<th>Player</th>
<th>Wins</th>
</tr>

</thead>


<tbody>


{#each rankings as player, index}

<tr>

<td>

{#if index === 0}
🥇 1st

{:else if index === 1}
🥈 2nd

{:else}
🥉 3rd

{/if}

</td>


<td>
{player.name}
</td>


<td>
{player.wins}
</td>


</tr>

{/each}


</tbody>

</table>


{:else}

<p>
Select a tournament to view rankings
</p>


{/if}



<style>

select {

padding:8px;

margin-bottom:20px;

}


table {

width:100%;

border-collapse:collapse;

}


th,td {

border:1px solid #ccc;

padding:12px;

text-align:center;

}


</style>