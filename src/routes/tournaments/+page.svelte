<script>
	let { data } = $props();
</script>

<h1>Tournament Management</h1>

<h2>Add Tournament</h2>

<form method="POST" action="?/addTournament">

	<label>Tournament Name</label><br>
	<input
		type="text"
		name="name"
		required
	>

	<br><br>

	<label>Location</label><br>
	<input
		type="text"
		name="location"
		required
	>

	<br><br>

	<label>Date</label><br>
	<input
	type="date"
	name="tournament_date"
	required
>

	<br><br>

	<button type="submit">
		Add Tournament
	</button>

</form>

<hr>

<h2>Tournament List</h2>

{#if data.tournaments.length === 0}

	<p>No tournaments found.</p>

{:else}

<table border="1">

	<thead>

	<tr>
		<th>ID</th>
		<th>Name</th>
		<th>Location</th>
		<th>Date</th>
		<th>Action</th>
	</tr>

	</thead>

	<tbody>

	{#each data.tournaments as tournament}

	<tr>

		<td>{tournament.id}</td>
		<td>{tournament.name}</td>
		<td>{tournament.location}</td>
		<td>{tournament.tournament_date}</td>

		<td>

			<a href="/tournaments/edit/{tournament.id}">
				<button type="button">Edit</button>
			</a>

			<br><br>

			<form method="POST" action="?/deleteTournament">

				<input
					type="hidden"
					name="id"
					value={tournament.id}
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

{/if}

<br>

<a href="/">⬅ Home</a>