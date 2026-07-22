<script>
    export let page;
    export let changePage;
</script>

<nav class="navbar">
    <h2>♟ Chess Tournament</h2>

    <button on:click={() => changePage("dashboard")}>Dashboard</button>
    <button on:click={() => changePage("players")}>Players</button>
    <button on:click={() => changePage("tournament")}>Tournament</button>
    <button on:click={() => changePage("matches")}>Matches</button>
    <button on:click={() => changePage("rankings")}>Rankings</button>
</nav>

<style>
.navbar{
    display:flex;
    gap:15px;
    padding:20px;
    background:#222;
    color:white;
    align-items:center;
}

button{
    padding:10px 15px;
    cursor:pointer;
}
</style>