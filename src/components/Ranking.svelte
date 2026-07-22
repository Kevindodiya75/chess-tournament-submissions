<script>
    import { matches } from "../stores/store.js";

    let rankings = [];

    $: {
        const scores = {};

        $matches.forEach(match => {

            if (!scores[match.winner.name]) {
                scores[match.winner.name] = 0;
            }

            scores[match.winner.name] += 3;

        });

        rankings = Object.entries(scores)
            .map(([name, points]) => ({
                name,
                points
            }))
            .sort((a, b) => b.points - a.points);
    }
</script>

<h2>🥇 Tournament Rankings</h2>

{#if rankings.length > 0}

<table>

    <thead>

        <tr>
            <th>Rank</th>
            <th>Player</th>
            <th>Points</th>
        </tr>

    </thead>

    <tbody>

    {#each rankings as player, index}

        <tr>

            <td>
                {#if index === 0}
                    🥇
                {:else if index === 1}
                    🥈
                {:else if index === 2}
                    🥉
                {:else}
                    {index + 1}
                {/if}
            </td>

            <td>{player.name}</td>

            <td>{player.points}</td>

        </tr>

    {/each}

    </tbody>

</table>

{:else}

<p>No rankings available.</p>

{/if}

<style>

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