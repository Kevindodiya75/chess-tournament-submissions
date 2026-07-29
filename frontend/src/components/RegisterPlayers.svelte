<script>
    import { onMount } from "svelte";

    import { getPlayers } from "../api/playerApi.js";
    import { getTournaments } from "../api/tournamentApi.js";
    import { registerPlayer } from "../api/registrationApi.js";

    let players = [];
    let tournaments = [];
    let selectedTournament = "";

    async function loadData() {
        players = await getPlayers();
        tournaments = await getTournaments();
    }

    async function register(id) {
        if (!selectedTournament) {
            alert("Select a tournament first");
            return;
        }

        const response = await registerPlayer(selectedTournament, id);

        alert(response.message);
    }

    onMount(loadData);
</script>

<h2>Register Players</h2>

<div class="select">
    <label>Select Tournament</label>

    <select bind:value={selectedTournament}>
        <option value="">Choose Tournament</option>

        {#each tournaments as tournament}
            <option value={tournament.id}>
                {tournament.name}
            </option>
        {/each}
    </select>
</div>

<table>
    <thead>
        <tr>
            <th>Name</th>
            <th>Rating</th>
            <th>Country</th>
            <th>Register</th>
        </tr>
    </thead>

    <tbody>
        {#each players as player}
            <tr>
                <td>{player.name}</td>
                <td>{player.rating}</td>
                <td>{player.country}</td>

                <td>
                    <button on:click={() => register(player.id)}>
                        Register
                    </button>
                </td>
            </tr>
        {/each}
    </tbody>
</table>

<style>
h2 {
    text-align: center;
}

.select {
    margin: 20px;
    text-align: center;
}

select {
    padding: 8px;
    margin-left: 10px;
}

table {
    width: 100%;
    border-collapse: collapse;
}

th,
td {
    border: 1px solid #ccc;
    padding: 10px;
    text-align: center;
}

th {
    background: #333;
    color: white;
}

button {
    padding: 8px 15px;
    cursor: pointer;
}
</style>