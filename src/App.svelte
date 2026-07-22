<script>
    import Dashboard from "./pages/Dashboard.svelte";
    import Players from "./pages/players.svelte";
    import Tournament from "./pages/tournament.svelte";
    import Matches from "./pages/Matches.svelte";
    import Ranking from "./pages/Ranking.svelte";

    let page = "dashboard";
</script>

<h1>Chess Tournament Management System</h1>

<nav>
    <button on:click={() => page = "dashboard"}>Dashboard</button>
    <button on:click={() => page = "players"}>Players</button>
    <button on:click={() => page = "tournament"}>Tournament</button>
    <button on:click={() => page = "matches"}>Matches</button>
    <button on:click={() => page = "ranking"}>Ranking</button>
</nav>

<hr>

{#if page === "dashboard"}
    <Dashboard />
{:else if page === "players"}
    <Players />
{:else if page === "tournament"}
    <Tournament />
{:else if page === "matches"}
    <Matches />
{:else if page === "ranking"}
    <Ranking />
{/if}