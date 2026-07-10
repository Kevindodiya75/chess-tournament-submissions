<script>
	let { data } = $props();
</script>

<h1>Random Match Generator</h1>

<form method="POST" action="?/generateMatches">

	<label>Select Tournament</label>

	<br><br>

	<select name="tournament_id">

		{#each data.tournaments as tournament}

			<option value={tournament.id}>
				{tournament.name}
			</option>

		{/each}

	</select>

	<br><br>

	<button type="submit">

		Generate Matches

	</button>

</form>

<hr>

<h2>Generated Matches</h2>

<table border="1">

<thead>

<tr>

<th>ID</th>

<th>Tournament</th>

<th>Player 1</th>

<th>Player 2</th>

<th>Winner</th>

</tr>

</thead>

<tbody>

{#each data.matches as match}

<tr>

<td>{match.id}</td>

<td>{match.tournament_name}</td>

<td>{match.player1}</td>

<td>{match.player2}</td>

<td>

🏆 {match.winner}

</td>

</tr>

{/each}

</tbody>

</table> 