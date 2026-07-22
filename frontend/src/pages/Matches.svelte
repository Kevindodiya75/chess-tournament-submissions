<script>
  import { onMount } from "svelte";

  import { getTournaments } from "../services/tournamentService";

  let tournaments = [];

  let selectedTournament = "";

  let matches = [];


  async function loadTournaments() {

    tournaments = await getTournaments();

  }



  async function generateMatches() {

    if (!selectedTournament) {

      alert("Select tournament");

      return;

    }


    const response = await fetch(
      `http://localhost:5000/matches/generate/${selectedTournament}`,
      {
        method:"POST"
      }
    );


    const data = await response.json();


    matches = data.matches;

  }



  async function loadMatches(){

    if(!selectedTournament)
      return;


    const response = await fetch(
      `http://localhost:5000/matches/${selectedTournament}`
    );


    matches = await response.json();

  }



  onMount(loadTournaments);

</script>


<h1>Match Generator</h1>


<select bind:value={selectedTournament}
on:change={loadMatches}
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


<br>


<button on:click={generateMatches}>
Generate Random Matches
</button>



<h2>Matches</h2>


{#each matches as match}


<div class="match">

<p>
<b>{match.player1}</b>

🆚

<b>{match.player2}</b>

</p>


<p>
Winner:
<strong>
{match.winner}
</strong>
</p>


</div>


{/each}



<style>

.match{

border:1px solid #ccc;

padding:15px;

margin:10px 0;

border-radius:8px;

}


button{

margin-top:15px;

padding:10px 20px;

}


select{

padding:8px;

}

</style>