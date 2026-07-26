<script>
import { players } from '../store.js';

$: sorted = [...$players].sort((a, b) => b.wins - a.wins);
</script>

<h2>Top 3 Players</h2>

{#each sorted.slice(0,3) as p, i}
    <p>{i + 1}. {p.name} - Wins: {p.wins}</p>
{/each}