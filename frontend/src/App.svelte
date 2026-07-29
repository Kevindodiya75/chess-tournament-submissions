<script>
  import Players from "./components/Players.svelte";
  import Tournaments from "./components/Tournaments.svelte";
  import Matches from "./components/Matches.svelte";
  import Rankings from "./components/Rankings.svelte";
  import RegisterPlayers from "./components/RegisterPlayers.svelte";

  let page = "players";
</script>

<h1>♟️ Chess Tournament Management System</h1>

<div class="menu">
  <button on:click={() => page = "players"}>Players</button>
  <button on:click={() => page = "tournaments"}>Tournaments</button>
  <button on:click={() => page = "matches"}>Matches</button>
  <button on:click={() => page = "rankings"}>Rankings</button>
  <button on:click={() => page = "register"}>Register Players</button>
</div>

{#if page === "players"}
    <Players />
{:else if page === "tournaments"}
    <Tournaments />
{:else if page === "register"}
    <RegisterPlayers />
{:else if page === "matches"}
    <Matches />
{:else if page === "rankings"}
    <Rankings />
{:else}
    <Players />
{/if}

<style>
h1{
    text-align:center;
}

.menu{
    display:flex;
    justify-content:center;
    gap:15px;
    margin:20px;
}

button{
    padding:10px 20px;
    cursor:pointer;
}
</style>