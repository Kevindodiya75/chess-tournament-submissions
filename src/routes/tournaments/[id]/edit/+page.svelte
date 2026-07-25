<script lang="ts">
	import { goto } from "$app/navigation";

	let { data } = $props();

	let name = $state(data.tournament.name);
	let location = $state(data.tournament.location);
	let startDate = $state(
		new Date(data.tournament.startDate).toISOString().split("T")[0]
	);
	let endDate = $state(
		new Date(data.tournament.endDate).toISOString().split("T")[0]
	);
	let description = $state(data.tournament.description ?? "");

	async function updateTournament() {
		const res = await fetch(`/api/tournaments/${data.tournament.id}`, {
			method: "PUT",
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
			goto("/tournaments");
		}
	}
</script>

<svelte:head>
	<title>Edit Tournament</title>
</svelte:head>

<div class="max-w-4xl mx-auto mt-10">

	<div class="bg-white shadow-lg rounded-lg p-8">

		<h1 class="text-3xl font-bold mb-6">
			Edit Tournament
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

			<div class="flex gap-4">

				<button
					onclick={updateTournament}
					class="bg-blue-600 hover:bg-blue-700 text-white px-6 py-3 rounded"
				>
					Update Tournament
				</button>

				<button
					onclick={() => goto("/tournaments")}
					class="bg-gray-500 hover:bg-gray-600 text-white px-6 py-3 rounded"
				>
					Cancel
				</button>

			</div>

		</div>

	</div>

</div>