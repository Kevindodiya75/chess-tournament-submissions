<script lang="ts">
	let { data } = $props();
</script>

<svelte:head>
	<title>Tournament Standings</title>
</svelte:head>

<div class="max-w-5xl mx-auto mt-10">

	<div class="bg-white shadow-lg rounded-lg p-8">

		<h1 class="text-3xl font-bold mb-6">
			Tournament Standings
		</h1>

		{#if data.leaderboard.length === 0}

			<p>No completed matches yet.</p>

		{:else}

			<table class="w-full border">

				<thead class="bg-gray-100">

					<tr>
						<th class="border p-3">Rank</th>
						<th class="border p-3">Player</th>
						<th class="border p-3">Wins</th>
						<th class="border p-3">Losses</th>
						<th class="border p-3">Points</th>
					</tr>

				</thead>

				<tbody>

					{#each data.leaderboard as player, index}

						<tr>

							<td class="border p-3">
								#{index + 1}
							</td>

							<td class="border p-3">
								{player.player}
							</td>

							<td class="border p-3">
								{player.wins}
							</td>

							<td class="border p-3">
								{player.losses}
							</td>

							<td class="border p-3 font-bold">
								{player.points}
							</td>

						</tr>

					{/each}

				</tbody>

			</table>

		{/if}

	</div>

</div>