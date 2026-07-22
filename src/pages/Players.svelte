<script>
    import { players } from "../stores/tournamentStore.js";

    let name = "";
    let age = "";
    let rating = "";
    let country = "";

    let search = "";
    let editingId = null;

    function addPlayer() {
        if (!name.trim() || !age || !rating || !country.trim()) {
            alert("Please fill all fields.");
            return;
        }

        if (editingId) {
            players.update(current =>
                current.map(player =>
                    player.id === editingId
                        ? {
                              ...player,
                              name,
                              age,
                              rating,
                              country
                          }
                        : player
                )
            );

            editingId = null;
        } else {
            players.update(current => [
                ...current,
                {
                    id: Date.now(),
                    name,
                    age,
                    rating,
                    country
                }
            ]);
        }

        clearForm();
    }

    function editPlayer(player) {
        editingId = player.id;
        name = player.name;
        age = player.age;
        rating = player.rating;
        country = player.country;
    }

    function deletePlayer(id) {
        players.update(current =>
            current.filter(player => player.id !== id)
        );
    }

    function clearForm() {
        name = "";
        age = "";
        rating = "";
        country = "";
    }

    $: filteredPlayers = $players.filter(player =>
        player.name.toLowerCase().includes(search.toLowerCase())
    );
</script>

<h2>👥 Player Management</h2>

<input bind:value={search} placeholder="🔍 Search Player">

<br><br>



<div class="form-container">

    <input bind:value={name} placeholder="Player Name">

    <input bind:value={age} type="number" placeholder="Age">

    <input bind:value={country} placeholder="Country">

    <input bind:value={rating} type="number" placeholder="Rating">

    <button on:click={addPlayer}>
        {editingId ? "Update Player" : "Add Player"}
    </button>

</div>

<hr>

{#if filteredPlayers.length === 0}
<p>No players found.</p>
{/if}

<table>
    <thead>
        <tr>
            <th>Name</th>
            <th>Age</th>
            <th>Country</th>
            <th>Rating</th>
            <th>Actions</th>
        </tr>
    </thead>

    <tbody>

    {#each filteredPlayers as player}

        <tr>

            <td>{player.name}</td>

            <td>{player.age}</td>

            <td>{player.country}</td>

            <td>{player.rating}</td>

            <td>

                <button on:click={() => editPlayer(player)}>
                    ✏️
                </button>

                <button on:click={() => deletePlayer(player.id)}>
                    🗑️
                </button>

            </td>

        </tr>

    {/each}

    </tbody>

</table>

<style>

input{
    margin:5px;
    padding:10px;
}

button{
    padding:8px 14px;
    margin:5px;
    cursor:pointer;
}

table{
    width:100%;
    border-collapse:collapse;
    margin-top:20px;
}

th,td{
    border:1px solid #ddd;
    padding:10px;
    text-align:center;
}

th{
    background:#2c3e50;
    color:white;
}

tr:nth-child(even){
    background:#f7f7f7;
}

</style>