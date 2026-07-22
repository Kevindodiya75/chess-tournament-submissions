<script>
    import { tournaments, players } from "../stores/store.js";

    let tournamentName = "";
    let editId = null;
    let selectedTournament = null;

    function addTournament() {

        if (!tournamentName.trim()) {
            alert("Enter tournament name");
            return;
        }

        tournaments.update(list => {

            if (editId) {

                return list.map(t =>
                    t.id === editId
                        ? { ...t, name: tournamentName }
                        : t
                );

            }

            return [
                ...list,
                {
                    id: Date.now(),
                    name: tournamentName,
                    players: []
                }
            ];

        });

        tournamentName = "";
        editId = null;
    }

    function editTournament(tournament) {

        editId = tournament.id;
        tournamentName = tournament.name;

    }

    function deleteTournament(id) {

        tournaments.update(list =>
            list.filter(t => t.id !== id)
        );

        if (selectedTournament?.id === id) {
            selectedTournament = null;
        }

    }

    function selectTournament(tournament) {

        selectedTournament = JSON.parse(JSON.stringify(tournament));

    }

    function togglePlayer(player) {

        if (!selectedTournament) return;

        const exists = selectedTournament.players.find(
            p => p.id === player.id
        );

        if (exists) {

            selectedTournament.players =
                selectedTournament.players.filter(
                    p => p.id !== player.id
                );

        } else {

            selectedTournament.players = [
                ...selectedTournament.players,
                player
            ];

        }

        selectedTournament = { ...selectedTournament };

    }

    function savePlayers() {

        tournaments.update(list =>
            list.map(t =>
                t.id === selectedTournament.id
                    ? selectedTournament
                    : t
            )
        );

        alert("Players assigned successfully!");

    }
</script>

<h2>🏆 Tournament Management</h2>

<div class="form">

    <input
        bind:value={tournamentName}
        placeholder="Tournament Name"
    />

    <button on:click={addTournament}>
        {editId ? "Update Tournament" : "Add Tournament"}
    </button>

</div>

<h3>Tournaments</h3>

<table>

<thead>

<tr>

<th>Name</th>
<th>Actions</th>

</tr>

</thead>

<tbody>

{#each $tournaments as tournament}

<tr>

<td>{tournament.name}</td>

<td>

<button on:click={() => selectTournament(tournament)}>
Select
</button>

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

{#if selectedTournament}

<h3>
Assign Players → {selectedTournament.name}
</h3>

{#each $players as player}

<label>

<input
    type="checkbox"
    checked={selectedTournament.players.some(p => p.id === player.id)}
    on:change={() => togglePlayer(player)}
/>

{player.name} ({player.rating})

</label>

<br>

{/each}

<br>

<button on:click={savePlayers}>
Save Players
</button>

{/if}

<style>

.form{
display:flex;
gap:10px;
margin:20px 0;
flex-wrap:wrap;
}

input{
padding:10px;
}

button{
padding:8px 14px;
cursor:pointer;
margin-right:5px;
}

table{
width:100%;
border-collapse:collapse;
margin-top:20px;
}

th,td{
border:1px solid #ccc;
padding:10px;
text-align:center;
}

th{
background:#eee;
}

label{
display:block;
margin:8px 0;
}

</style>