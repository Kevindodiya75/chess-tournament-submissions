<script>
import { players, matches } from '../store.js';

function runMatches() {
    let shuffled = [...$players].sort(() => Math.random() - 0.5);

    for (let i = 0; i < shuffled.length; i += 2) {
        if (shuffled[i + 1]) {
            let winner = Math.random() > 0.5 ? shuffled[i] : shuffled[i + 1];

            matches.update(m => [...m, {
                p1: shuffled[i].name,
                p2: shuffled[i + 1].name,
                winner: winner.name
            }]);

            players.update(p => {
                return p.map(pl => {
                    if (pl.name === winner.name) {
                        pl.wins += 1;
                    }
                    return pl;
                });
            });
        }
    }
}
</script>

<h2>Match System</h2>

<button on:click={runMatches}>Run Matches</button>

<ul>
{#each $matches as m}
    <li>{m.p1} vs {m.p2} → Winner: {m.winner}</li>
{/each}
</ul>