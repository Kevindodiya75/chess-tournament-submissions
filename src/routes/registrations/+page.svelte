<script lang="ts">
	let { data } = $props();

	let selectedTournament = $state("");

	let selectedPlayer = $state(
		data.user.role === "PLAYER" ? data.user.id : ""
	);

	async function registerPlayer() {
		const res = await fetch("/api/registrations", {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			body: JSON.stringify({
				tournamentId: selectedTournament,
				playerId: selectedPlayer
			})
		});

		const result = await res.json();
		alert(result.message);

		if (res.ok) {
			location.reload();
		}
	}

	async function deleteRegistration(id: string) {
		if (!confirm("Are you sure you want to delete this registration?")) {
			return;
		}

		const res = await fetch(`/api/registrations/${id}`, {
			method: "DELETE"
		});

		const result = await res.json();
		alert(result.message);

		if (res.ok) {
			location.reload();
		}
	}
</script>

<svelte:head>
	<title>Tournament Registration</title>
</svelte:head>

<div class="max-w-5xl mx-auto mt-10">

	<!-- Register Player Section -->
	{#if data.user.role !== "ORGANIZER"}

	<div class="bg-white shadow rounded-lg p-8 mb-8">

		<h1 class="text-3xl font-bold mb-6">
			Register Player
		</h1>

		<div class="space-y-4">

			{#if data.user.role === "PLAYER"}

				<div class="border rounded p-3 bg-gray-100">
					<strong>Player:</strong> {data.user.name}
				</div>

			{:else if data.user.role === "ADMIN"}

				<select
					bind:value={selectedPlayer}
					class="border rounded p-3 w-full"
				>
					<option value="">Select Player</option>

					{#each data.players as player}
						<option value={player.id}>
							{player.name}
						</option>
					{/each}

				</select>

			{/if}

			<select
				bind:value={selectedTournament}
				class="border rounded p-3 w-full"
			>
				<option value="">Select Tournament</option>

				{#each data.tournaments as tournament}
					<option value={tournament.id}>
						{tournament.name}
					</option>
				{/each}

			</select>

		</div>

		<button
			onclick={registerPlayer}
			class="mt-6 bg-blue-600 text-white px-6 py-3 rounded hover:bg-blue-700"
		>
			Register
		</button>

	</div>

	{/if}

	<!-- Registered Players -->

	<div class="bg-white shadow rounded-lg p-8">

		<h2 class="text-2xl font-bold mb-6">
			Registered Players
		</h2>

		<table class="w-full border">

			<thead class="bg-gray-100">

				<tr>
					<th class="border p-2">Player</th>
					<th class="border p-2">Tournament</th>
					<th class="border p-2">Registered On</th>

					{#if data.user.role !== "ORGANIZER"}
						<th class="border p-2">Actions</th>
					{/if}

				</tr>

			</thead>

			<tbody>

				{#each data.registrations as registration}

					<tr>

						<td class="border p-2">
							{registration.user.name}
						</td>

						<td class="border p-2">
							{registration.tournament.name}
						</td>

						<td class="border p-2">
							{new Date(registration.createdAt).toLocaleDateString()}
						</td>

						{#if data.user.role !== "ORGANIZER"}

							<td class="border p-2">

								<button
									onclick={() => deleteRegistration(registration.id)}
									class="bg-red-600 hover:bg-red-700 text-white px-3 py-1 rounded"
								>
									Delete
								</button>

							</td>

						{/if}

					</tr>

				{/each}

			</tbody>

		</table>

	</div>

</div>