<script>
	import { onMount } from "svelte";

	let tournament_id = $state("");
	let player_id = $state("");

	let tournaments = $state([]);
	let players = $state([]);
	let tournamentPlayers = $state([]);

	onMount(async () => {
		await loadTournaments();
		await loadPlayers();
		await loadTournamentPlayers();
	});

	async function loadTournaments() {
		const res = await fetch("/api/tournaments");
		tournaments = await res.json();
	}

	async function loadPlayers() {
		const res = await fetch("/api/players");
		players = await res.json();
	}

	async function loadTournamentPlayers() {
		const res = await fetch("/api/tournament-players");
		tournamentPlayers = await res.json();
	}

	async function addPlayer() {

		if (!tournament_id || !player_id) {
			alert("Select Tournament and Player");
			return;
		}

		const response = await fetch("/api/tournament-players", {

			method: "POST",

			headers: {
				"Content-Type": "application/json"
			},

			body: JSON.stringify({
				tournament_id,
				player_id
			})

		});

		const result = await response.json();

		if (result.success) {

			alert("Player Added");

			tournament_id = "";
			player_id = "";

			loadTournamentPlayers();

		} else {

			alert(result.error);

		}
	}
</script>

<h1>Add Player To Tournament</h1>

<br>

<label>Tournament</label>

<br>

<select bind:value={tournament_id}>

	<option value="">Select Tournament</option>

	{#each tournaments as tournament}

		<option value={tournament.id}>

			{tournament.name}

		</option>

	{/each}

</select>

<br><br>

<label>Player</label>

<br>

<select bind:value={player_id}>

	<option value="">Select Player</option>

	{#each players as player}

		<option value={player.id}>

			{player.name}

		</option>

	{/each}

</select>

<br><br>

<button onclick={addPlayer}>

	Add Player

</button>

<hr>

<h2>Tournament Players</h2>

<table border="1" cellpadding="10">

	<thead>

	<tr>

		<th>ID</th>

		<th>Tournament</th>

		<th>Player</th>

	</tr>

	</thead>

	<tbody>

	{#each tournamentPlayers as item}

	<tr>

		<td>{item.id}</td>

		<td>{item.tournament_name}</td>

		<td>{item.player_name}</td>

	</tr>

	{/each}

	</tbody>

</table>