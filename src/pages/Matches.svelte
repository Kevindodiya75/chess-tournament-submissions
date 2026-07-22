<script>
    import { tournaments, players, matches } from "../stores/tournamentStore.js";

    function generateMatches() {

        if ($tournaments.length === 0) {
            alert("Create a tournament first.");
            return;
        }

        const tournament = $tournaments[0];

        let participantList = tournament.players
            .map(id => $players.find(player => player.id === id))
            .filter(Boolean);

        if (participantList.length < 2) {
            alert("Minimum 2 players required.");
            return;
        }

        participantList = [...participantList].sort(() => Math.random() - 0.5);

        let generatedMatches = [];

        let board = 1;

        for (let i = 0; i < participantList.length - 1; i += 2) {

            const white = participantList[i];

            const black = participantList[i + 1];

            const winner =
                Math.random() > 0.5
                    ? white.name
                    : black.name;

            generatedMatches.push({

                id: Date.now() + i,

                tournament: tournament.tournamentName,

                round: 1,

                board,

                white: white.name,

                black: black.name,

                winner,

                date: new Date().toLocaleDateString()

            });

            board++;
        }

        matches.set(generatedMatches);
    }
</script>

<h2>♟ Match Generator</h2>

<button on:click={generateMatches}>
Generate Matches
</button>

<hr>

{#if $matches.length===0}

<p>No Matches Generated.</p>

{/if}

{#each $matches as match}

<div class="match-card">

<h3>{match.tournament}</h3>

<p>Round : {match.round}</p>

<p>Board : {match.board}</p>

<p>⚪ White : {match.white}</p>

<p>⚫ Black : {match.black}</p>

<p>🏆 Winner : {match.winner}</p>

<p>📅 {match.date}</p>

</div>

{/each}

<style>

.match-card{

border:1px solid #ddd;

padding:20px;

margin:20px auto;

width:60%;

border-radius:12px;

box-shadow:0 0 8px #ccc;

}

button{

padding:12px 20px;

cursor:pointer;

}

</style>