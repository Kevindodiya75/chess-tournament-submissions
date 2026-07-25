<script lang="ts">
	let { data } = $props();
</script>

<svelte:head>
	<title>Tournament Rankings</title>
</svelte:head>

<div class="max-w-4xl mx-auto mt-10">
	<div class="bg-white shadow-lg rounded-lg p-8">

		<h1 class="text-3xl font-bold text-center mb-6">
			🏆 Tournament Rankings
		</h1>

		<table class="w-full border border-gray-300">
			<thead class="bg-gray-100">
				<tr>
					<th class="border p-3">Rank</th>
					<th class="border p-3">Player</th>
					<th class="border p-3">Wins</th>
					<th class="border p-3">Points</th>
				</tr>
			</thead>

			<tbody>
				{#each data.rankings as player, index}

					<tr class="text-center">

						<td class="border p-3 font-bold">
							{#if index === 0}
								🥇 1st
							{:else if index === 1}
								🥈 2nd
							{:else}
								🥉 3rd
							{/if}
						</td>

						<td class="border p-3">
							{player.name}
						</td>

						<td class="border p-3">
							{player.wins}
						</td>

						<td class="border p-3">
							{player.points}
						</td>

					</tr>

				{/each}
			</tbody>
		</table>

	</div>
</div>