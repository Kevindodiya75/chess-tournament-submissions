<script>
	let { data } = $props();
</script>

<h1>Edit Tournament</h1>

<form method="POST" action="?/updateTournament">

	<p>Tournament Name</p>

	<input
		type="text"
		name="name"
		value={data.tournament.name}
		required
	>

	<br><br>

	<p>Location</p>

	<input
		type="text"
		name="location"
		value={data.tournament.location}
		required
	>

	<br><br>

	<p>Date</p>

	<input
		type="date"
		name="tournament_date"
		value={new Date(data.tournament.tournament_date).toISOString().split('T')[0]}
		required
	>

	<br><br>

	<button type="submit">
		Update Tournament
	</button>

</form>

<br>

<a href="/tournaments">⬅ Back</a>