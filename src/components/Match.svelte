<script>
    import { tournaments, matches } from "../stores/store.js";

    let generatedMatches = [];

    function shuffle(array) {
        const arr = [...array];

        for (let i = arr.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            [arr[i], arr[j]] = [arr[j], arr[i]];
        }

        return arr;
    }

    function generateMatches(tournament) {

        if (!tournament.players || tournament.players.length < 2) {
            alert("Add at least 2 players to the tournament.");
            return;
        }

        const shuffled = shuffle(tournament.players);

        generatedMatches = [];

        for (let i = 0; i < shuffled.length; i += 2) {

            if (i + 1 < shuffled.length) {

                const player1 = shuffled[i];
                const player2 = shuffled[i + 1];

                const winner =
                    Math.random() > 0.5
                        ? player1
                        : player2;

                generatedMatches.push({
                    player1,
                    player2,
                    winner
                });

            }

        }

        matches.set(generatedMatches);
    }
</script>

<h2>🎲 Match Generator</h2>

{#each $tournaments as tournament}

<div class="card">

    <h3>{tournament.name}</h3>

    <p>
        Players: {tournament.players.length}
    </p>

    <button on:click={() => generateMatches(tournament)}>
        Start Tournament
    </button>

</div>

{/each}

{#if generatedMatches.length}

<h2>Generated Matches</h2>

<table>

    <thead>

        <tr>
            <th>Player 1</th>
            <th>Player 2</th>
            <th>Winner</th>
        </tr>

    </thead>

    <tbody>

    {#each generatedMatches as match}

        <tr>

            <td>{match.player1.name}</td>

            <td>{match.player2.name}</td>

            <td>🏆 {match.winner.name}</td>

        </tr>

    {/each}

    </tbody>

</table>

{/if}

<style>

.card{
    border:1px solid #ccc;
    padding:15px;
    margin:20px 0;
}

button{
    padding:10px 15px;
    cursor:pointer;
}

table{
    width:100%;
    border-collapse:collapse;
    margin-top:20px;
}

th,td{
    border:1px solid #ccc;
    padding:10px;
    text-align:center;
}

th{
    background:#eee;
}

</style>