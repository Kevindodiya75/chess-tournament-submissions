<script lang="ts">
	let { data } = $props();
</script>

<svelte:head>
	<title>Dashboard</title>
</svelte:head>

<div class="max-w-7xl mx-auto mt-10">

	<h1 class="text-4xl font-bold mb-8">
		Chess Tournament Dashboard
	</h1>

	<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-6">

		<div class="bg-blue-600 text-white rounded-lg p-6 shadow">
			<h2 class="text-lg">Players</h2>
			<p class="text-4xl font-bold mt-3">{data.totalPlayers}</p>
		</div>

		<div class="bg-green-600 text-white rounded-lg p-6 shadow">
			<h2 class="text-lg">Tournaments</h2>
			<p class="text-4xl font-bold mt-3">{data.totalTournaments}</p>
		</div>

		<div class="bg-yellow-500 text-white rounded-lg p-6 shadow">
			<h2 class="text-lg">Matches</h2>
			<p class="text-4xl font-bold mt-3">{data.totalMatches}</p>
		</div>

		<div class="bg-red-600 text-white rounded-lg p-6 shadow">
			<h2 class="text-lg">Completed</h2>
			<p class="text-4xl font-bold mt-3">{data.completedMatches}</p>
		</div>

	</div>

</div>