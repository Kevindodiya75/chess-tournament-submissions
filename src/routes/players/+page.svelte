<script>
	let { data } = $props();
</script>

<h1>Player Management</h1>

<h2>Add Player</h2>

<form method="POST" action="?/addPlayer">
	<p>Name</p>
	<input
		type="text"
		name="name"
		required
	/>

	<p>Age</p>
	<input
		type="number"
		name="age"
		required
	/>

	<p>Rating</p>
	<input
		type="number"
		name="rating"
		required
	/>

	<br><br>

	<button type="submit">
		Add Player
	</button>
</form>

<hr>

<h2>Players</h2>

{#if data.players.length === 0}
	<p>No players found.</p>
{:else}

<table border="1">

<thead>

<tr>
<th>ID</th>
<th>Name</th>
<th>Age</th>
<th>Rating</th>
<th>Action</th>
</tr>

</thead>

<tbody>

{#each data.players as player}

<tr>

<td>{player.id}</td>

<td>{player.name}</td>

<td>{player.age}</td>

<td>{player.rating}</td>

<td>

<a href="/players/edit/{player.id}">
<button>
Edit
</button>
</a>

<br><br>

<form method="POST" action="?/deletePlayer">

<input
	type="hidden"
	name="id"
	value={player.id}
/>

<button type="submit">

Delete

</button>

</form>

</td>

</tr>

{/each}

</tbody>

</table>

{/if}

<br>

<a href="/">Home</a>