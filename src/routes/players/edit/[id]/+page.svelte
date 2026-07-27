<script>
	let { data } = $props();
</script>

<h1>Edit Player</h1>

<form method="POST" action="?/updatePlayer">

	<label>Name</label><br>
	<input
		type="text"
		name="name"
		value={data.player.name}
		required
	>

	<br><br>

	<label>Age</label><br>
	<input
		type="number"
		name="age"
		value={data.player.age}
		required
	>

	<br><br>

	<label>Rating</label><br>
	<input
		type="number"
		name="rating"
		value={data.player.rating}
		required
	>

	<br><br>

	<button type="submit">
		Update Player
	</button>

</form>

<br>

<a href="/players">
	⬅ Back to Players
</a>