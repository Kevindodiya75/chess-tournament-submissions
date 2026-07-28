<script>
    import { players } from "../store/store.js";

    let playerName = "";
    let editId = null;
    let isEditing = false;

    $: playerList = $players;

    function addPlayer() {
        if (playerName.trim() === "") return;

        if (isEditing) {
            players.update(list =>
                list.map(player =>
                    player.id === editId
                        ? { ...player, name: playerName }
                        : player
                )
            );

            isEditing = false;
            editId = null;
        } else {
            players.update(list => [
                ...list,
                {
                    id: Date.now(),
                    name: playerName
                }
            ]);
        }

        playerName = "";
    }

    function editPlayer(player) {
        playerName = player.name;
        editId = player.id;
        isEditing = true;
    }

    function deletePlayer(id) {
        players.update(list =>
            list.filter(player => player.id !== id)
        );
    }
</script>

<section id="players">

<h2>Player Management</h2>

<div class="player-form">
    <input
        type="text"
        bind:value={playerName}
        placeholder="Enter player name"
    />

    <button on:click={addPlayer}>
        {#if isEditing}
            Update Player
        {:else}
            Add Player
        {/if}
    </button>
</div>

<h3>Players List</h3>

<table>
    <thead>
        <tr>
            <th>ID</th>
            <th>Player Name</th>
            <th>Action</th>
        </tr>
    </thead>

    <tbody>
        {#each playerList as player}
            <tr>
                <td>{player.id}</td>
                <td>{player.name}</td>
                <td>
                    <button on:click={() => editPlayer(player)}>
                        Edit
                    </button>

                    <button on:click={() => deletePlayer(player.id)}>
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
    margin-top: 20px;
    text-align: center;
}

.player-form {
    display: flex;
    align-items: center;
    gap: 10px;
    margin: 20px 0;
}

input {
    padding: 10px;
    width: 250px;
}

button {
    padding: 10px 20px;
    cursor: pointer;
    margin-right: 5px;
}

h3 {
    text-align: center;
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
    background-color: Navy;
    color: white;
}
</style>