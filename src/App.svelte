<script>
    import Navbar from "./components/Navbar.svelte";
    import Player from "./components/Player.svelte";
    import Tournament from "./components/Tournament.svelte";
    import Match from "./components/Match.svelte";
    import Ranking from "./components/Ranking.svelte";
</script>

<Navbar />

<section id="players">
    <Player />
</section>

<hr>

<section id="tournaments">
    <Tournament />
</section>

<hr>

<section id="matches">
    <Match />
</section>

<hr>

<section id="rankings">
    <Ranking />
</section>