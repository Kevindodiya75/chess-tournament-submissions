<script>
	let { data } = $props();
</script>

<h1>Assign Players to Tournament</h1>

<form method="POST" action="?/assignPlayer">

	<p>Select Tournament</p>

	<select name="tournament_id">

		{#each data.tournaments as tournament}

			<option value={tournament.id}>
				{tournament.name}
			</option>

		{/each}

	</select>

	<br><br>

	<p>Select Player</p>

	<select name="player_id">

		{#each data.players as player}

			<option value={player.id}>
				{player.name}
			</option>

		{/each}

	</select>

	<br><br>

	<button type="submit">
		Assign Player
	</button>

</form>

<hr>

<h2>Assigned Players</h2>

<table border="1">

    <thead>
        <tr>
            <th>ID</th>
            <th>Tournament</th>
            <th>Player</th>
            <th>Action</th>
        </tr>
    </thead>

    <tbody>

        {#each data.assigned as item}

            <tr>

                <td>{item.id}</td>
                <td>{item.tournament_name}</td>
                <td>{item.player_name}</td>

                <td>

                    <form method="POST" action="?/deleteAssignment">

                        <input
                            type="hidden"
                            name="id"
                            value={item.id}
                        >

                        <button type="submit">
                            Delete
                        </button>

                    </form>

                </td>

            </tr>

        {/each}

    </tbody>

</table>

<br>

<a href="/">⬅ Home</a>