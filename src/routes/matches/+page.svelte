<script>
	import { onMount } from 'svelte';

	let player1_id = $state("");
	let player2_id = $state("");
	let tournament_id = $state("");
	let winner_id = $state("");
	let played_on = $state("");

	let matches = $state([]);

	// Load all matches
	async function loadMatches() {
		const response = await fetch("/api/matches");
		matches = await response.json();
	}

	onMount(() => {
		loadMatches();
	});

	// Add Match Manually
	async function addMatch() {

		if (
			!player1_id ||
			!player2_id ||
			!tournament_id ||
			!winner_id ||
			!played_on
		) {
			alert("Please fill all fields");
			return;
		}

		const response = await fetch("/api/matches", {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			body: JSON.stringify({
				player1_id,
				player2_id,
				tournament_id,
				winner_id,
				played_on
			})
		});

		const result = await response.json();

		if (result.success) {

			alert("Match Added Successfully");

			player1_id = "";
			player2_id = "";
			tournament_id = "";
			winner_id = "";
			played_on = "";

			await loadMatches();

		} else {

			alert(result.error);

		}
	}

	// Generate Matches Automatically
	async function generateMatches() {

		if (!tournament_id) {
			alert("Please enter Tournament ID");
			return;
		}

		const response = await fetch("/api/generate-matches", {

			method: "POST",

			headers: {
				"Content-Type": "application/json"
			},

			body: JSON.stringify({
				tournament_id
			})

		});

		const result = await response.json();

		if (result.success) {

			alert(result.message);

			await loadMatches();

		} else {

			alert(result.error);

		}
	}
</script>

<h1>♟ Match Management</h1>

<label>Player 1 ID</label><br>
<input
	type="number"
	bind:value={player1_id}
	placeholder="Enter Player 1 ID"
/>

<br><br>

<label>Player 2 ID</label><br>
<input
	type="number"
	bind:value={player2_id}
	placeholder="Enter Player 2 ID"
/>

<br><br>

<label>Tournament ID</label><br>
<input
	type="number"
	bind:value={tournament_id}
	placeholder="Enter Tournament ID"
/>

<br><br>

<label>Winner ID</label><br>
<input
	type="number"
	bind:value={winner_id}
	placeholder="Enter Winner ID"
/>

<br><br>

<label>Played On</label><br>
<input
	type="date"
	bind:value={played_on}
/>

<br><br>

<button onclick={addMatch}>
	Add Match
</button>

<button onclick={generateMatches}>
	🎲 Generate Matches
</button>

<hr>

<h2>Matches List</h2>

<table>
	<thead>
		<tr>
			<th>ID</th>
			<th>Player 1</th>
			<th>Player 2</th>
			<th>Tournament</th>
			<th>Played On</th>
			<th>Winner</th>
		</tr>
	</thead>

	<tbody>
		{#each matches as match}
			<tr>
				<td>{match.id}</td>
				<td>{match.player1}</td>
				<td>{match.player2}</td>
				<td>{match.tournament}</td>
				<td>{match.played_on}</td>
				<td>{match.winner}</td>
			</tr>
		{/each}
	</tbody>
</table>

<style>
	h1{
		margin-bottom:20px;
	}

	input{
		width:300px;
		padding:8px;
		margin-bottom:15px;
		font-size:15px;
	}

	button{
		padding:10px 20px;
		margin-right:10px;
		cursor:pointer;
		font-size:15px;
	}

	table{
		width:100%;
		border-collapse:collapse;
		margin-top:20px;
	}

	th,td{
		border:1px solid #ccc;
		padding:10px;
		text-align:left;
	}

	th{
		background:#f2f2f2;
	}
</style>