<script>
    import { tournaments, players } from "../store/store.js";

    let tournamentName = "";
    let editId = null;
    let isEditing = false;
    let selectedPlayers = [];

    $: tournamentList = $tournaments;

    function addTournament() {
        if (tournamentName.trim() === "") return;

        if (isEditing) {
            tournaments.update(list =>
                list.map(tournament =>
                    tournament.id === editId
                        ? {
                              ...tournament,
                              name: tournamentName,
                              players: selectedPlayers
                          }
                        : tournament
                )
            );

            isEditing = false;
            editId = null;
        } else {
            tournaments.update(list => [
                ...list,
                {
                    id: Date.now(),
                    name: tournamentName,
                    players: selectedPlayers
                }
            ]);
        }

        tournamentName = "";
        selectedPlayers = [];
    }

    function editTournament(tournament) {
        tournamentName = tournament.name;
        editId = tournament.id;
        isEditing = true;
        selectedPlayers = [...tournament.players];
    }

    function deleteTournament(id) {
        tournaments.update(list =>
            list.filter(tournament => tournament.id !== id)
        );
    }
</script>

<section id="tournaments">

<h2>Tournament Management</h2>

<div class="tournament-form">
    <input
        type="text"
        bind:value={tournamentName}
        placeholder="Enter tournament name"
    />

    <button on:click={addTournament}>
        {#if isEditing}
            Update Tournament
        {:else}
            Add Tournament
        {/if}
    </button>
</div>

<h3>Select Players</h3>

{#each $players as player}
    <div>
        <label>
            <input
                type="checkbox"
                bind:group={selectedPlayers}
                value={player.name}
            />
            {player.name}
        </label>
    </div>
{/each}

<h3>Tournament List</h3>

<table>
    <thead>
        <tr>
            <th>ID</th>
            <th>Tournament Name</th>
            <th>Players</th>
            <th>Action</th>
        </tr>
    </thead>

    <tbody>
        {#each tournamentList as tournament}
            <tr>
                <td>{tournament.id}</td>
                <td>{tournament.name}</td>
                <td>{tournament.players.join(", ")}</td>
                <td>
                    <button on:click={() => editTournament(tournament)}>
                        Edit
                    </button>

                    <button on:click={() => deleteTournament(tournament.id)}>
                        Delete
                    </button>
                </td>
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

.tournament-form {
    display: flex;
    align-items: center;
    gap: 10px;
    margin: 20px 0;
}

input[type="text"] {
    padding: 10px;
    width: 250px;
}

button {
    padding: 10px 20px;
    cursor: pointer;
    margin-right: 5px;
}

h3 {
    margin-top: 20px;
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
</style>