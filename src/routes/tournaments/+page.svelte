<script lang="ts">
    import { goto } from '$app/navigation';

    let { data } = $props();
    let search = $state("");
	const itemsPerPage = 5;
    let currentPage = $state(1);
    let name = $state("");
    let location = $state("");
    let startDate = $state("");
    let endDate = $state("");
    let description = $state("");

	const totalPages = $derived(
	Math.ceil(filteredTournaments.length / itemsPerPage)
);

const paginatedTournaments = $derived(
	filteredTournaments.slice(
		(currentPage - 1) * itemsPerPage,
		currentPage * itemsPerPage
	)
);

async function createTournament() {
	const res = await fetch("/api/tournaments", {
		method: "POST",
		headers: {
			"Content-Type": "application/json"
		},
		body: JSON.stringify({
			name,
			location,
			startDate,
			endDate,
			description
		})
	});

	const result = await res.json();

	alert(result.message);

	if (res.ok) {
		location.reload();
	}
}


	
	async function deleteTournament(id: string) {
	if (!confirm("Are you sure you want to delete this tournament?")) {
		return;
	}

	const res = await fetch(`/api/tournaments/${id}`, {
		method: "DELETE"
	});

	const result = await res.json();

	alert(result.message);

	if (res.ok) {
		location.reload();
	}
}

    const filteredTournaments = $derived(
	 data.tournaments.filter((tournament) =>
		tournament.name.toLowerCase().includes(search.toLowerCase()) ||
		tournament.location.toLowerCase().includes(search.toLowerCase())
	)
);
</script>

<svelte:head>
	<title>Tournaments</title>
</svelte:head>

<div class="max-w-6xl mx-auto mt-10">
{#if data.user.role === "ORGANIZER"}

	<!-- Create Tournament -->

	<div class="bg-white shadow-lg rounded-lg p-8 mb-8">

		<h1 class="text-3xl font-bold mb-6">
	Create Tournament
</h1>

		<div class="space-y-4">

			<input
				bind:value={name}
				type="text"
				placeholder="Tournament Name"
				class="w-full border rounded p-3"
			/>

			<input
				bind:value={location}
				type="text"
				placeholder="Location"
				class="w-full border rounded p-3"
			/>

			<input
				bind:value={startDate}
				type="date"
				class="w-full border rounded p-3"
			/>

			<input
				bind:value={endDate}
				type="date"
				class="w-full border rounded p-3"
			/>

			<textarea
				bind:value={description}
				rows="4"
				placeholder="Description"
				class="w-full border rounded p-3"
			></textarea>

			<button
	onclick={createTournament}
	class="bg-blue-600 hover:bg-blue-700 text-white px-6 py-3 rounded"
>
	Create Tournament
</button>

		</div>

	</div>
	{/if}

	<!-- Tournament List -->
	<div class="mb-6">
	<input
	bind:value={search}
	oninput={() => (currentPage = 1)}
	type="text"
	placeholder="🔍 Search Tournament..."
	class="flex-1 border rounded-lg p-3"
/>
</div>

	<div class="bg-white shadow-lg rounded-lg p-8">

		<h2 class="text-2xl font-bold mb-6">
			My Tournaments
		</h2>

		{#if data.tournaments.length === 0}

			<p class="text-gray-500">
				No tournaments found.
			</p>

		{:else}

			<table class="w-full border-collapse border border-gray-300">

				<thead class="bg-gray-100">

					<tr>
						<th class="border p-3">Tournament</th>
						<th class="border p-3">Location</th>
						<th class="border p-3">Start Date</th>
						<th class="border p-3">End Date</th>
						<th class="border p-3">Description</th>
						<th class="border p-3">Actions</th>
					</tr>

				</thead>

				<tbody>

					{#each paginatedTournaments as tournament}

						<tr class="hover:bg-gray-50">

							<td class="border p-3">
	<a
		href={`/tournaments/${tournament.id}`}
		class="text-blue-600 hover:text-blue-800 hover:underline font-semibold"
	>
		{tournament.name}
	</a>
</td>

							<td class="border p-3">
								{tournament.location}
							</td>

							<td class="border p-3">
								{new Date(tournament.startDate).toLocaleDateString()}
							</td>

							<td class="border p-3">
								{new Date(tournament.endDate).toLocaleDateString()}
							</td>

							<td class="border p-3">
								{tournament.description}
							</td>

							<td class="border p-3">

    {#if data.user.role === "ADMIN" || data.user.role === "ORGANIZER"}

        <div class="flex gap-2">

           <button
    onclick={() => goto(`/tournaments/${tournament.id}/edit`)}
    class="bg-yellow-500 hover:bg-yellow-600 text-white px-3 py-1 rounded"
>
    Edit
</button>

            <button
                onclick={() => deleteTournament(tournament.id)}
                class="bg-red-600 hover:bg-red-700 text-white px-3 py-1 rounded"
            >
                Delete
            </button>

        </div>

    {/if}

</td>
						</tr>

					{/each}

				</tbody>

			</table>
			<div class="flex justify-between items-center mt-6">

	<button
		onclick={() => {
			if (currentPage > 1) currentPage--;
		}}
		disabled={currentPage === 1}
		class="bg-gray-500 text-white px-4 py-2 rounded disabled:opacity-50"
	>
		Previous
	</button>

	<p>
		Page {currentPage} of {totalPages}
	</p>

	<button
		onclick={() => {
			if (currentPage < totalPages) currentPage++;
		}}
		disabled={currentPage === totalPages || totalPages === 0}
		class="bg-gray-500 text-white px-4 py-2 rounded disabled:opacity-50"
	>
		Next
	</button>

</div>

		{/if}

	</div>

</div>