<script>
    import { onMount } from "svelte";
    import { getPlayers, addPlayer, deletePlayer } from "../api/playerApi.js";

    let players = [];

    let name = "";
    let rating = "";
    let age = "";
    let country = "";

    async function loadPlayers() {
        try {
            players = await getPlayers();
            console.log("Players:", players);
        } catch (err) {
            console.error(err);
        }
    }

    async function createPlayer() {
        if (!name || !rating || !age || !country) {
            alert("Please fill all fields");
            return;
        }

        await addPlayer({
            name,
            rating: Number(rating),
            age: Number(age),
            country
        });

        name = "";
        rating = "";
        age = "";
        country = "";

        await loadPlayers();
    }

    async function removePlayer(id) {
        if (confirm("Delete this player?")) {
            await deletePlayer(id);
            await loadPlayers();
        }
    }

    onMount(() => {
        loadPlayers();
    });
</script>

<h2>Players</h2>

<div class="form">
    <input bind:value={name} placeholder="Name" />
    <input bind:value={rating} type="number" placeholder="Rating" />
    <input bind:value={age} type="number" placeholder="Age" />
    <input bind:value={country} placeholder="Country" />

    <button on:click={createPlayer}>
        Add Player
    </button>
</div>

<table>
    <thead>
        <tr>
            <th>Name</th>
            <th>Rating</th>
            <th>Age</th>
            <th>Country</th>
            <th>Action</th>
        </tr>
    </thead>

    <tbody>
        {#if players.length === 0}
            <tr>
                <td colspan="5">No players found.</td>
            </tr>
        {:else}
            {#each players as player}
                <tr>
                    <td>{player.name}</td>
                    <td>{player.rating}</td>
                    <td>{player.age}</td>
                    <td>{player.country}</td>
                    <td>
                        <button on:click={() => removePlayer(player.id)}>
                            Delete
                        </button>
                    </td>
                </tr>
            {/each}
        {/if}
    </tbody>
</table>

<style>
h2{
    text-align:center;
    margin:20px 0;
}

.form{
    display:flex;
    gap:10px;
    justify-content:center;
    margin-bottom:20px;
    flex-wrap:wrap;
}

input{
    padding:10px;
    width:180px;
}

button{
    padding:10px 18px;
    cursor:pointer;
}

table{
    width:100%;
    border-collapse:collapse;
    margin-top:20px;
}

th,
td{
    border:1px solid #ccc;
    padding:12px;
    text-align:center;
}

th{
    background:#333;
    color:white;
}
</style>