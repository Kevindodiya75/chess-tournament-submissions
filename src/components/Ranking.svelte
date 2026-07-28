<script>
    import { matches } from "../store/store.js";

    $: ranking = calculateRanking($matches);

    function calculateRanking(matchList) {
        let score = {};

        matchList.forEach(match => {
            if (!score[match.winner]) {
                score[match.winner] = 0;
            }

            score[match.winner]++;
        });

        return Object.entries(score)
            .map(([player, wins]) => ({
                player,
                wins
            }))
            .sort((a, b) => b.wins - a.wins);
    }
</script>

<section id="rankings">

<h2>🏆 Player Rankings</h2>

<table>
    <thead>
        <tr>
            <th>Rank</th>
            <th>Player</th>
            <th>Wins</th>
        </tr>
    </thead>

    <tbody>
        {#each ranking.slice(0, 3) as player, index}
            <tr>
                <td>
                    {#if index === 0}
                        🥇 1st
                    {:else if index === 1}
                        🥈 2nd
                    {:else}
                        🥉 3rd
                    {/if}
                </td>

                <td>{player.player}</td>
                <td>{player.wins}</td>
            </tr>
        {/each}
    </tbody>
</table>

</section>

<style>
h2{
    text-align:center;
    margin-top:30px;
}

table{
    width:100%;
    border-collapse:collapse;
    margin-top:20px;
}

th,td{
    border:1px solid #ccc;
    padding:10px;
    text-align:left;
}

th{
    background-color: Navy;
    color:white;
}
</style>