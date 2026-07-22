<script>
    import { matches } from "../stores/tournamentStore.js";

    let rankings = [];

    $: {
        const scores = {};

        $matches.forEach(match => {
            scores[match.winner] = (scores[match.winner] || 0) + 1;
        });

        rankings = Object.entries(scores)
            .sort((a, b) => b[1] - a[1]);
    }
</script>

<h2>🏆 Final Rankings</h2>

{#if rankings.length === 0}
<p>No matches generated yet.</p>

{:else}

<table border="1" cellpadding="10" cellspacing="0">
    <thead>
        <tr>
            <th>Rank</th>
            <th>Player</th>
            <th>Wins</th>
        </tr>
    </thead>

    <tbody>

    {#each rankings as [player, wins], index}

        <tr>

            <td>

                {#if index===0}
                    🥇 1st
                {:else if index===1}
                    🥈 2nd
                {:else if index===2}
                    🥉 3rd
                {:else}
                    {index+1}
                {/if}

            </td>

            <td>{player}</td>

            <td>{wins}</td>

        </tr>

    {/each}

    </tbody>

</table>

{/if}