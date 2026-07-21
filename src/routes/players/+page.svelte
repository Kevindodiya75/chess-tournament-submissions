<script>
	import { onMount } from 'svelte';

	let name = $state("");
	let age = $state("");
	let country = $state("");
	let rating = $state("");
	let email = $state("");

	let players = $state([]);

	// Load all players
	async function loadPlayers() {
		const response = await fetch("/api/players");
		players = await response.json();
	}

	onMount(() => {
		loadPlayers();
	});

	// Add new player
	async function addPlayer() {

		if (!name || !age || !country || !rating || !email) {
			alert("Please fill all fields");
			return;
		}

		const response = await fetch("/api/players", {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			body: JSON.stringify({
				name,
				age,
				country,
				rating,
				email
			})
		});

		const result = await response.json();

		if (result.success) {

			alert("Player Added Successfully");

			name = "";
			age = "";
			country = "";
			rating = "";
			email = "";

			await loadPlayers();

		} else {

			alert(result.error);

		}
	}
</script>

<h1>♟ Player Management</h1>

<label for="name">Name</label><br>
<input
	id="name"
	bind:value={name}
	placeholder="Enter Name"
/>

<br><br>

<label for="age">Age</label><br>
<input
	id="age"
	type="number"
	bind:value={age}
	placeholder="Enter Age"
/>

<br><br>

<label for="country">Country</label><br>
<input
	id="country"
	bind:value={country}
	placeholder="Enter Country"
/>

<br><br>

<label for="rating">Rating</label><br>
<input
	id="rating"
	type="number"
	bind:value={rating}
	placeholder="Enter Rating"
/>

<br><br>

<label for="email">Email</label><br>
<input
	id="email"
	type="email"
	bind:value={email}
	placeholder="Enter Email"
/>

<br><br>

<button type="button" onclick={addPlayer}>
	Add Player
</button>

<hr>

<h2>Players List</h2>

<table>
	<thead>
		<tr>
			<th>ID</th>
			<th>Name</th>
			<th>Age</th>
			<th>Country</th>
			<th>Rating</th>
			<th>Email</th>
		</tr>
	</thead>

	<tbody>
		{#each players as player}
			<tr>
				<td>{player.id}</td>
				<td>{player.name}</td>
				<td>{player.age}</td>
				<td>{player.country}</td>
				<td>{player.rating}</td>
				<td>{player.email}</td>
			</tr>
		{/each}
	</tbody>
</table>

<style>
	h1 {
		margin-bottom: 20px;
	}

	input {
		width: 300px;
		padding: 8px;
		font-size: 15px;
	}

	button {
		padding: 10px 18px;
		cursor: pointer;
		font-size: 15px;
		margin-bottom: 20px;
	}

	table {
		width: 100%;
		border-collapse: collapse;
		margin-top: 20px;
	}

	th,
	td {
		border: 1px solid #ccc;
		padding: 10px;
		text-align: left;
	}

	th {
		background-color: #f2f2f2;
	}

	tr:nth-child(even) {
		background-color: #fafafa;
	}
</style>