<script>

import Navbar from "./components/Navbar.svelte";

import Player from "./components/Player.svelte";

import Tournament from "./components/Tournament.svelte";

import Match from "./components/Match.svelte";

import Ranking from "./components/Ranking.svelte";



let page = "players";


</script>





<Navbar bind:page />





{#if page === "players"}


<Player />


{/if}





{#if page === "tournament"}


<Tournament />


{/if}





{#if page === "match"}


<Match />


{/if}





{#if page === "ranking"}


<Ranking />


{/if}