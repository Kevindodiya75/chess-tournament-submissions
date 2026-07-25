<script lang="ts">
	let { data } = $props();

	let selectedTournament = $state("");

	async function generateFixtures() {
		if (!selectedTournament) {
			alert("Please select a tournament.");
			return;
		}

		const res = await fetch("/api/matches/generate", {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			body: JSON.stringify({
				tournamentId: selectedTournament
			})
		});

		const result = await res.json();
		alert(result.message);

		if (res.ok) {
			location.reload();
		}
	}

	async function updateWinner(matchId: string, winnerName: string) {
		if (!winnerName) return;

		const res = await fetch(`/api/matches/${matchId}`, {
			method: "PUT",
			headers: {
				"Content-Type": "application/json"
			},
			body: JSON.stringify({
				winnerName
			})
		});

		const result = await res.json();
		alert(result.message);

		if (res.ok) {
			location.reload();
		}
	}
</script>

<svelte:head>
	<title>Matches</title>
</svelte:head>

<div class="max-w-6xl mx-auto mt-10">

	<!-- Organizer Only -->
	{#if data.user.role === "ORGANIZER"}

	<div class="bg-white shadow rounded-lg p-8 mb-8">

		<h1 class="text-3xl font-bold mb-6">
			Generate Fixtures
		</h1>

		<div class="flex gap-4">

			<select
				bind:value={selectedTournament}
				class="border rounded p-3 flex-1"
			>
				<option value="">Select Tournament</option>

				{#each data.tournaments as tournament}
					<option value={tournament.id}>
						{tournament.name}
					</option>
				{/each}

			</select>

			<button
				onclick={generateFixtures}
				class="bg-blue-600 hover:bg-blue-700 text-white px-6 py-3 rounded"
			>
				Generate Fixtures
			</button>

		</div>

	</div>

	{/if}

	<div class="bg-white shadow rounded-lg p-8">

		<h2 class="text-2xl font-bold mb-6">
			Generated Matches
		</h2>

		{#if data.matches.length === 0}

			<p class="text-gray-500">
				No matches generated yet.
			</p>

		{:else}

		<table class="w-full border-collapse border border-gray-300">

			<thead class="bg-gray-100">
				<tr>
					<th class="border p-3">Tournament</th>
					<th class="border p-3">Round</th>
					<th class="border p-3">Player 1</th>
					<th class="border p-3">Player 2</th>
					<th class="border p-3">Winner</th>
					<th class="border p-3">Status</th>
				</tr>
			</thead>

			<tbody>

				{#each data.matches as match}

				<tr>

					<td class="border p-3">
						{match.tournament.name}
					</td>

					<td class="border p-3">
						{match.round}
					</td>

					<td class="border p-3">
						{match.player1Name}
					</td>

					<td class="border p-3">
						{match.player2Name}
					</td>

					<td class="border p-3">

						{#if data.user.role === "ORGANIZER"}

							{#if match.status === "Pending"}

								<select
									class="border rounded p-2"
									onchange={(e) =>
										updateWinner(
											match.id,
											(e.currentTarget as HTMLSelectElement).value
										)
									}
								>
									<option value="">Select Winner</option>
									<option value={match.player1Name}>
										{match.player1Name}
									</option>
									<option value={match.player2Name}>
										{match.player2Name}
									</option>
								</select>

							{:else}

								<strong>{match.winnerName}</strong>

							{/if}

						{:else}

							<strong>{match.winnerName ?? "-"}</strong>

						{/if}

					</td>

					<td class="border p-3">
						{match.status}
					</td>

				</tr>

				{/each}

			</tbody>

		</table>

		{/if}

	</div>

</div>