<script>
import { players } from '../store.js';

let name = '';

function addPlayer() {
    players.update(p => [...p, { id: Date.now(), name, wins: 0 }]);
    name = '';
}
</script>

<h2>Players</h2>

<input bind:value={name} placeholder="Enter player name" />
<button on:click={addPlayer}>Add Player</button>

<ul>
{#each $players as p}
    <li>{p.name}</li>
{/each}
</ul>