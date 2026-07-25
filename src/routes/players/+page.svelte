<script lang="ts">
	let { data } = $props();

	let editing = $state(false);
	let editingId = $state("");

	let fullName = $state("");
	let fideId = $state("");
	let email = $state("");
	let phone = $state("");
	let rating = $state(0);
	let country = $state("");
	let dateOfBirth = $state("");

	async function savePlayer() {
		const url = editing
			? `/api/players/${editingId}`
			: "/api/players";

		const method = editing ? "PUT" : "POST";

		const res = await fetch(url, {
			method,
			headers: {
				"Content-Type": "application/json"
			},
			body: JSON.stringify({
				fullName,
				fideId,
				email,
				phone,
				rating,
				country,
				dateOfBirth
			})
		});

		const result = await res.json();
		alert(result.message);

		if (res.ok) {
			location.reload();
		}
	}

	function editPlayer(player: any) {
		editing = true;
		editingId = player.id;

		fullName = player.fullName;
		fideId = player.fideId ?? "";
		email = player.email ?? "";
		phone = player.phone ?? "";
		rating = player.rating;
		country = player.country ?? "";
		dateOfBirth = player.dateOfBirth
			? new Date(player.dateOfBirth).toISOString().split("T")[0]
			: "";
	}

	async function deletePlayer(id: string) {
		if (!confirm("Delete this player?")) return;

		const res = await fetch(`/api/players/${id}`, {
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
	<title>Players</title>
</svelte:head>

<div class="max-w-6xl mx-auto mt-10">

	<div class="bg-white shadow rounded-lg p-8 mb-8">

		<h1 class="text-3xl font-bold mb-6">
			{editing ? "Edit Player" : "Add Player"}
		</h1>

		<div class="grid grid-cols-2 gap-4">

			<input bind:value={fullName} placeholder="Full Name" class="border p-3 rounded">

			<input bind:value={fideId} placeholder="FIDE ID" class="border p-3 rounded">

			<input bind:value={email} placeholder="Email" class="border p-3 rounded">

			<input bind:value={phone} placeholder="Phone" class="border p-3 rounded">

			<input bind:value={rating} type="number" placeholder="Rating" class="border p-3 rounded">

			<input bind:value={country} placeholder="Country" class="border p-3 rounded">

			<input bind:value={dateOfBirth} type="date" class="border p-3 rounded">

		</div>

		<button
			onclick={savePlayer}
			class="mt-6 bg-blue-600 text-white px-6 py-3 rounded hover:bg-blue-700"
		>
			{editing ? "Update Player" : "Add Player"}
		</button>

	</div>

	<div class="bg-white shadow rounded-lg p-8">

		<h2 class="text-2xl font-bold mb-6">
			Players
		</h2>

		<table class="w-full border">

			<thead class="bg-gray-100">

				<tr>
					<th class="border p-2">Name</th>
					<th class="border p-2">FIDE</th>
					<th class="border p-2">Rating</th>
					<th class="border p-2">Country</th>
					<th class="border p-2">Actions</th>
				</tr>

			</thead>

			<tbody>

				{#each data.players as player}

					<tr>

						<td class="border p-2">{player.fullName}</td>
						<td class="border p-2">{player.fideId}</td>
						<td class="border p-2">{player.rating}</td>
						<td class="border p-2">{player.country}</td>

						<td class="border p-2">

							<div class="flex gap-2">

								<button
									onclick={() => editPlayer(player)}
									class="bg-yellow-500 text-white px-3 py-1 rounded"
								>
									Edit
								</button>

								<button
									onclick={() => deletePlayer(player.id)}
									class="bg-red-600 text-white px-3 py-1 rounded"
								>
									Delete
								</button>

							</div>

						</td>

					</tr>

				{/each}

			</tbody>

		</table>

	</div>

</div>