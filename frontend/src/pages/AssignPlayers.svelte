<script>
  import { onMount } from "svelte";

  import { getPlayers } from "../services/playerService";
  import { getTournaments } from "../services/tournamentService";

  let players = [];
  let tournaments = [];

  let selectedTournament = "";
  let selectedPlayers = [];


  async function loadData() {
    players = await getPlayers();
    tournaments = await getTournaments();
  }


  function togglePlayer(id) {

    if (selectedPlayers.includes(id)) {

      selectedPlayers = selectedPlayers.filter(
        playerId => playerId !== id
      );

    } else {

      selectedPlayers = [
        ...selectedPlayers,
        id
      ];

    }

    console.log("Selected Players:", selectedPlayers);
  }



  async function assignPlayers() {

    if (!selectedTournament) {
      alert("Please select a tournament");
      return;
    }


    if (selectedPlayers.length === 0) {
      alert("Please select at least one player");
      return;
    }


    try {

      for (const playerId of selectedPlayers) {

        const response = await fetch(
          "http://localhost:5000/tournamentPlayers",
          {
            method: "POST",

            headers: {
              "Content-Type": "application/json"
            },

            body: JSON.stringify({
              tournament_id: Number(selectedTournament),
              player_id: Number(playerId)
            })
          }
        );


        const result = await response.json();

        console.log("Server Response:", result);

      }


      alert("Players added successfully");


      selectedPlayers = [];


    } catch(error) {

      console.error("Error:", error);

      alert(error.message);

    }

  }



  onMount(loadData);

</script>



<h1>Add Players To Tournament</h1>



<select bind:value={selectedTournament}>

  <option value="">
    Select Tournament
  </option>


  {#each tournaments as tournament}

    <option value={tournament.id}>
      {tournament.name}
    </option>

  {/each}

</select>



<h3>Select Players</h3>



{#each players as player}

  <label>

    <input
      type="checkbox"
      checked={selectedPlayers.includes(player.id)}
      on:change={() => togglePlayer(player.id)}
    />

    {player.name}

  </label>


{/each}



<br>


<button
  on:click={assignPlayers}
  disabled={!selectedTournament}
>
  Add Players
</button>




<style>

h1 {
  margin-bottom: 20px;
}


label {
  display:block;
  margin:8px 0;
}


select {

  padding:8px;

  width:250px;

}


button {

  margin-top:20px;

  padding:10px 20px;

  cursor:pointer;

}

</style>