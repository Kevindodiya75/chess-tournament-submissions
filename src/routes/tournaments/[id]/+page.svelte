<script lang="ts">
	let { data } = $props();

	const tournament = data.tournament;
</script>

<svelte:head>
	<title>{tournament.name}</title>
</svelte:head>

<div class="max-w-5xl mx-auto mt-10">

	<div class="bg-white shadow-lg rounded-lg p-8">

		<h1 class="text-4xl font-bold mb-6">
			🏆 {tournament.name}
		</h1>

		<div class="space-y-3">

			<p>
				<strong>📍 Location:</strong>
				{tournament.location}
			</p>

			<p>
				<strong>📅 Start Date:</strong>
				{new Date(tournament.startDate).toLocaleDateString()}
			</p>

			<p>
				<strong>📅 End Date:</strong>
				{new Date(tournament.endDate).toLocaleDateString()}
			</p>

			<p>
				<strong>📝 Description:</strong>
				{tournament.description || "No description available"}
			</p>

		</div>

	</div>

</div>

<div class="bg-white shadow-lg rounded-lg p-8 mt-8">

	<h2 class="text-2xl font-bold mb-6">
		👥 Registered Players
	</h2>

	{#if tournament.registrations.length === 0}

		<p class="text-gray-500">
			No players have registered yet.
		</p>

	{:else}

		<table class="w-full border border-gray-300">

			<thead class="bg-gray-100">

				<tr>
					<th class="border p-3">#</th>
					<th class="border p-3">Player Name</th>
					<th class="border p-3">Email</th>
				</tr>

			</thead>

			<tbody>

				{#each tournament.registrations as registration, index}

					<tr>

						<td class="border p-3">
							{index + 1}
						</td>

						<td class="border p-3">
							{registration.user.name}
						</td>

						<td class="border p-3">
							{registration.user.email}
						</td>

					</tr>

				{/each}

			</tbody>

		</table>

	{/if}

</div>