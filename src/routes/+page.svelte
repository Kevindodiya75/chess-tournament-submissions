<script lang="ts">
</script>

<svelte:head>
	<title>Chess Tournament Management System</title>
</svelte:head>

<div class="min-h-screen flex flex-col items-center justify-center bg-gray-100">
	<h1 class="text-5xl font-bold text-gray-800 mb-4">
		♟️ Chess Tournament Management System
	</h1>

	<p class="text-gray-600 text-lg mb-8">
		Manage tournaments, players, matches and results.
	</p>

	<div class="flex gap-4">
		<a
			href="/login"
			class="bg-blue-600 text-white px-6 py-3 rounded-lg hover:bg-blue-700"
		>
			Login
		</a>

		<a
			href="/register"
			class="bg-green-600 text-white px-6 py-3 rounded-lg hover:bg-green-700"
		>
			Register
		</a>
	</div>
</div>