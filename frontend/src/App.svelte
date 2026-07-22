<script>
  import Players from "./pages/Players.svelte";
  import Tournaments from "./pages/Tournaments.svelte";
  import AssignPlayers from "./pages/AssignPlayers.svelte";
  import Matches from "./pages/Matches.svelte";
  import Rankings from "./pages/Rankings.svelte";


  let page = "players";

</script>


<nav>

<button on:click={() => page = "players"}>
Players
</button>


<button on:click={() => page = "tournaments"}>
Tournaments
</button>


<button on:click={() => page = "assign"}>
Assign Players
</button>


<button on:click={() => page = "matches"}>
Matches
</button>

<button on:click={() => page="rankings"}>
Rankings
</button>


</nav>



<div class="content">

{#if page === "players"}

<Players />

{:else if page === "tournaments"}

<Tournaments />

{:else if page === "assign"}

<AssignPlayers />

{:else if page === "matches"}

<Matches />

{:else}

<Rankings />

{/if}

</div>



<style>

nav {

margin-bottom:20px;

}


button {

margin-right:10px;

padding:10px 15px;

cursor:pointer;

}

.content {

  max-width: 1200px;

  margin: auto;

  padding: 30px;

}

</style>