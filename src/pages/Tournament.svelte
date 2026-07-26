<script>
import { tournaments, players } from '../store.js';

let tname = '';

function createTournament() {
    tournaments.update(t => [...t, { id: Date.now(), name: tname, players: [] }]);
    tname = '';
}

function addPlayerToTournament(tid, player) {
    tournaments.update(t => {
        return t.map(tour => {
            if (tour.id === tid) {
                tour.players.push(player);
            }
            return tour;
        });
    });
}
</script>

<h2>Tournaments</h2>

<input bind:value={tname} placeholder="Tournament name" />
<button on:click={createTournament}>Create Tournament</button>

{#each $tournaments as t}
    <h3>{t.name}</h3>

    <p>Add Players:</p>
    {#each $players as p}
        <button on:click={() => addPlayerToTournament(t.id, p)}>
            {p.name}
        </button>
    {/each}

    <p>Players in Tournament:</p>
    <ul>
        {#each t.players as p}
            <li>{p.name}</li>
        {/each}
    </ul>
{/each}