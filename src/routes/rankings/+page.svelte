<script>
	import { onMount } from 'svelte';

	let players = $state([]);

	async function loadRankings() {

		const response = await fetch("/api/rankings");

		players = await response.json();
	}

	onMount(() => {
		loadRankings();
	});
</script>

<h1>🏆 Player Rankings</h1>

<table border="1" cellpadding="10">

	<thead>
		<tr>
			<th>Rank</th>
			<th>Name</th>
			<th>Country</th>
			<th>Rating</th>
		</tr>
	</thead>

	<tbody>

		{#each players as player, index}

			<tr>
				<td>{index + 1}</td>
				<td>{player.name}</td>
				<td>{player.country}</td>
				<td>{player.rating}</td>
			</tr>

		{/each}

	</tbody>

</table>

<style>

	h1{
		margin-bottom:20px;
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

	tr:nth-child(even){
		background:#fafafa;
	}

</style>