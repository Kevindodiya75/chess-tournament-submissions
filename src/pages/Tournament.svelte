<script>
    import { tournaments, players } from "../stores/tournamentStore.js";

    let tournamentName = "";
    let location = "";
    let date = "";
    let type = "Knockout";

    let selectedPlayers = [];
    let editingId = null;
    let search = "";

    function togglePlayer(playerId) {
        if (selectedPlayers.includes(playerId)) {
            selectedPlayers = selectedPlayers.filter(id => id !== playerId);
        } else {
            selectedPlayers = [...selectedPlayers, playerId];
        }
    }

    function saveTournament() {

        if (!tournamentName || !location || !date) {
            alert("Please fill all fields.");
            return;
        }

        if (editingId) {

            tournaments.update(list =>
                list.map(t =>
                    t.id === editingId
                        ? {
                            ...t,
                            tournamentName,
                            location,
                            date,
                            type,
                            players: selectedPlayers
                        }
                        : t
                )
            );

            editingId = null;

        } else {

            tournaments.update(list => [
                ...list,
                {
                    id: Date.now(),
                    tournamentName,
                    location,
                    date,
                    type,
                    players: selectedPlayers
                }
            ]);
        }

        clearForm();
    }

    function editTournament(t) {

        editingId = t.id;

        tournamentName = t.tournamentName;
        location = t.location;
        date = t.date;
        type = t.type;
        selectedPlayers = [...t.players];
    }

    function deleteTournament(id) {
        tournaments.update(list =>
            list.filter(t => t.id !== id)
        );
    }

    function clearForm() {
        tournamentName = "";
        location = "";
        date = "";
        type = "Knockout";
        selectedPlayers = [];
    }

    function playerNames(ids) {
        return ids
            .map(id => $players.find(p => p.id === id)?.name)
            .filter(Boolean)
            .join(", ");
    }

    $: filteredTournaments = $tournaments.filter(t =>
        t.tournamentName.toLowerCase().includes(search.toLowerCase())
    );
</script>

<h2>🏆 Tournament Management</h2>

<input bind:value={search} placeholder="🔍 Search Tournament">

<br><br>

<div class="form-container">

<input bind:value={tournamentName} placeholder="Tournament Name">

<input bind:value={location} placeholder="Location">

<input bind:value={date} type="date">

<select bind:value={type}>
    <option>Knockout</option>
    <option>Round Robin</option>
</select>

<h3>Select Players</h3>

{#if $players.length === 0}

<p>No Players Available</p>

{:else}

{#each $players as player}

<label>

<input
type="checkbox"
checked={selectedPlayers.includes(player.id)}
on:change={() => togglePlayer(player.id)}
>

{player.name}

</label>

{/each}

{/if}

<button on:click={saveTournament}>

{editingId ? "Update Tournament" : "Create Tournament"}

</button>

</div>

<hr>

<table>

<thead>

<tr>

<th>Name</th>

<th>Location</th>

<th>Date</th>

<th>Type</th>

<th>Players</th>

<th>Actions</th>

</tr>

</thead>

<tbody>

{#each filteredTournaments as tournament}

<tr>

<td>{tournament.tournamentName}</td>

<td>{tournament.location}</td>

<td>{tournament.date}</td>

<td>{tournament.type}</td>

<td>{playerNames(tournament.players)}</td>

<td>

<button on:click={() => editTournament(tournament)}>
✏️
</button>

<button on:click={() => deleteTournament(tournament.id)}>
🗑️
</button>

</td>

</tr>

{/each}

</tbody>

</table>

<style>

.form-container{
width:60%;
margin:auto;
display:flex;
flex-direction:column;
gap:12px;
}

input,select{

padding:10px;

}

table{

width:100%;
margin-top:20px;
border-collapse:collapse;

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

button{

padding:8px 14px;
cursor:pointer;

}

</style>