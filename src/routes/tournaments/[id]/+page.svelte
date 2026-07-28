<script lang="ts">
let { data } = $props();
let editable = $state(false);
const locked = $derived(data.matches.length > 0 || data.tournament.status === "COMPLETED");
</script>

<h1>Tournament Details</h1>

<h2>Edit Tournament</h2>

<form method="POST" action="?/updateTournament">

    <input
        type="text"
        name="title"
        value={data.tournament.title}
        required
        disabled={locked || !editable}
        />

    <input
        type="text"
        name="location"
        value={data.tournament.location}
        required
        disabled={locked || !editable}
        />

    <input
        type="date"
        name="date"
        value={data.tournament.date.toISOString().split("T")[0]}
        required
        disabled={locked || !editable}
        />

    {#if data.matches.length === 0 && data.tournament.status !== "COMPLETED"}
    <button
        type="button"
        onclick={() => (editable = !editable)}
        >
        {editable ? "Cancel" : "Edit"}

    </button>
    {/if}

    <button
        type="submit"
        disabled={locked || !editable}
        >
        {#if data.matches.length > 0 || data.tournament.status === "COMPLETED"}
        Tournament Locked
        {:else}
        Update Tournament
        {/if}
    </button>

</form>

<hr>

<div class="card">
    <p><strong>Name:</strong> {data.tournament.title}</p>
    <p><strong>Location:</strong> {data.tournament.location}</p>
    <p><strong>Date:</strong> {data.tournament.date.toISOString().split("T")[0]}</p>
    <p><strong>Status:</strong> {data.tournament.status}</p>
</div>

<hr />

<h2>Registered Players ({data.tournament.players.length})</h2>

{#if data.tournament.players.length === 0}
<p>No players registered.</p>
{:else}
<table>
    <thead>
        <tr>
            <th>ID</th>
            <th>Name</th>
        </tr>
    </thead>

    <tbody>
        {#each data.tournament.players as tp}
        <tr>
            <td>{tp.player.id}</td>
            <td>{tp.player.name}</td>
        </tr>
        {/each}
    </tbody>
</table>
{/if}

<hr />

<h2>Add Player</h2>

<form method="POST" action="?/addPlayer">
    <select
        name="playerId"
        required
        disabled={
        data.matches.length > 0 ||
        data.tournament.status === "COMPLETED"
        }
        >
        {#each data.players as player}
        <option value={player.id}>
            {player.name}
        </option>
        {/each}
    </select>

    <button
        type="submit"
        disabled={
        data.matches.length > 0 ||
        data.tournament.status === "COMPLETED"
        }
        >
        {#if data.matches.length > 0 || data.tournament.status === "COMPLETED"}
        Player Registration Closed
        {:else}
        Add Player
        {/if}
    </button>
</form>

<hr />

<h2>Matches</h2>

<form method="POST" action="?/generateMatches">
    <button
        type="submit"
        disabled={data.tournament.status === "COMPLETED"}
        >
        {#if data.tournament.status === "COMPLETED"}
        Tournament Completed
        {:else}
        Generate Matches
        {/if}
    </button>
</form>

<br>

{#if data.matches.length === 0}

<p>No matches generated.</p>

{:else}

<table>
    <thead>
        <tr>
            <th>Round</th>
            <th>Player 1</th>
            <th>Player 2</th>
            <th>Winner</th>
        </tr>
    </thead>

    <tbody>
        {#each data.matches as match}
        <tr>
            <td>{match.round}</td>
            <td>{match.player1.name}</td>
            <td>{match.player2.name}</td>
            <td>
                {#if match.winner}
                🏆 {match.winner.name}
                {:else}
                -
                {/if}
            </td>
        </tr>
        {/each}
    </tbody>
</table>

{/if}

<hr />

<h2>Play Tournament</h2>

<form method="POST" action="?/play">
    <button
        type="submit"
        disabled={data.tournament.status === "COMPLETED"}
        >
        {#if data.tournament.status === "COMPLETED"}
        Tournament Completed
        {:else}
        Play Tournament
        {/if}
    </button>
</form>

<hr />

<h2>Final Rankings</h2>

{#if data.rankings}

<table>
    <thead>
        <tr>
            <th>Position</th>
            <th>Player</th>
        </tr>
    </thead>

    <tbody>
        <tr>
            <td>🥇 Champion</td>
            <td>{data.rankings.champion.name}</td>
        </tr>

        <tr>
            <td>🥈 Runner-up</td>
            <td>{data.rankings.runnerUp.name}</td>
        </tr>

        {#if data.rankings.third}
        <tr>
            <td>🥉 Third Place</td>
            <td>{data.rankings.third.name}</td>
        </tr>
        {/if}
    </tbody>
</table>

{:else}

<p>Tournament not completed yet.</p>

{/if}

<br>

<a href="/tournaments">
    <button type="button">
        ← Back to Tournaments
    </button>
</a>

<style>
h1,
h2 {
  margin-bottom: 10px;
}

.card {
  border: 1px solid #ccc;
  padding: 15px;
  margin-bottom: 20px;
}

table {
  width: 100%;
  border-collapse: collapse;
  margin: 10px 0 20px;
}

th,
td {
  border: 1px solid #ccc;
  padding: 10px;
  text-align: center;
}

th {
  background: #f2f2f2;
}

form {
  margin: 10px 0;
}

select,
button {
  padding: 8px;
}

button {
  cursor: pointer;
}
</style>
