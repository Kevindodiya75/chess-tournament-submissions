<script>
    import { players } from "../stores/store.js";

    let playerName = "";
    let playerRating = "";
    let editId = null;

    function addPlayer() {

        if (!playerName || !playerRating) {
            alert("Please fill all fields");
            return;
        }

        players.update(list => {

            if (editId) {

                return list.map(player =>
                    player.id === editId
                        ? {
                            ...player,
                            name: playerName,
                            rating: playerRating
                        }
                        : player
                );

            }

            return [
                ...list,
                {
                    id: Date.now(),
                    name: playerName,
                    rating: playerRating
                }
            ];

        });

        playerName = "";
        playerRating = "";
        editId = null;
    }

    function editPlayer(player) {

        editId = player.id;
        playerName = player.name;
        playerRating = player.rating;

    }

    function deletePlayer(id) {

        players.update(list =>
            list.filter(player => player.id !== id)
        );

    }
</script>

<h2>👤 Player Management</h2>

<div class="form">

    <input
        bind:value={playerName}
        placeholder="Player Name"
    />

    <input
        type="number"
        bind:value={playerRating}
        placeholder="Rating"
    />

    <button on:click={addPlayer}>
        {editId ? "Update Player" : "Add Player"}
    </button>

</div>

<table>

<thead>

<tr>

<th>Name</th>
<th>Rating</th>
<th>Actions</th>

</tr>

</thead>

<tbody>

{#each $players as player}

<tr>

<td>{player.name}</td>

<td>{player.rating}</td>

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

<style>

.form{

display:flex;
gap:10px;
margin-bottom:20px;
flex-wrap:wrap;

}

input{

padding:10px;
width:220px;

}

button{

padding:10px 15px;
cursor:pointer;

}

table{

width:100%;
border-collapse:collapse;

}

th,td{

border:1px solid #ddd;
padding:10px;
text-align:center;

}

th{

background:#eee;

}

</style>