<script>
export let page;
</script>

<nav>

<button on:click={()=>page="players"}>
Players
</button>

<button on:click={()=>page="tournament"}>
Tournament
</button>

<button on:click={()=>page="match"}>
Matches
</button>

<button on:click={()=>page="ranking"}>
Ranking
</button>

</nav>

<style>

nav{

background:#222;

padding:15px;

display:flex;

justify-content:center;

gap:20px;

}

button{

background:white;

border:none;

padding:10px 20px;

font-size:16px;

}

button:hover{

background:orange;

}

</style>