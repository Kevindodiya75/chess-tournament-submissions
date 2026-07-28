<script>
    import { tournaments, matches } from "../store/store.js";

    $: tournamentList = $tournaments;

    function generateMatches(tournament) {

        if (tournament.players.length < 2) {
            alert("At least 2 players are required!");
            return;
        }

        let newMatches = [];

        for (let i = 0; i < tournament.players.length; i += 2) {

            if (i + 1 < tournament.players.length) {

                const player1 = tournament.players[i];
                const player2 = tournament.players[i + 1];

                // Random winner
                const winner = Math.random() < 0.5 ? player1 : player2;

                newMatches.push({
                    id: Date.now() + i,
                    tournament: tournament.name,
                    player1,
                    player2,
                    winner
                });

            }
        }

        // Remove old matches of this tournament
        matches.update(list => {
            const remainingMatches = list.filter(
                match => match.tournament !== tournament.name
            );

            return [...remainingMatches, ...newMatches];
        });

        alert("Matches Generated Successfully!");
    }
</script>

<section id="matches">

<h2>Match Management</h2>

<table>
    <thead>
        <tr>
            <th>Tournament</th>
            <th>Players</th>
            <th>Action</th>
        </tr>
    </thead>

    <tbody>
        {#each tournamentList as tournament}
            <tr>
                <td>{tournament.name}</td>

                <td>{tournament.players.join(", ")}</td>

                <td>
                    <button on:click={() => generateMatches(tournament)}>
                        Generate Matches
                    </button>
                </td>
            </tr>
        {/each}
    </tbody>
</table>

<h3>Generated Matches</h3>

<table>
    <thead>
        <tr>
            <th>Tournament</th>
            <th>Player 1</th>
            <th>Player 2</th>
            <th>Winner</th>
        </tr>
    </thead>

    <tbody>
        {#each $matches as match}
            <tr>
                <td>{match.tournament}</td>
                <td>{match.player1}</td>
                <td>{match.player2}</td>
                <td><strong>{match.winner}</strong></td>
            </tr>
        {/each}
    </tbody>
</table>

</section>

<style>
h2 {
    text-align: center;
    margin-top: 20px;
}

h3 {
    text-align: center;
    margin-top: 30px;
}

table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 20px;
}

th,
td {
    border: 1px solid #ccc;
    padding: 10px;
    text-align: left;
}

th {
    background-color: #0B1F8C;
    color: white;
}

button {
    padding: 8px 15px;
    cursor: pointer;
}
</style>