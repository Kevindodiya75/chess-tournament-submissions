<script lang="ts">
	import "../app.css";
	let { data, children } = $props();
</script>

<svelte:head>
	<title>Chess Tournament System</title>
</svelte:head>

<nav class="bg-slate-900 shadow-lg">
	<div class="max-w-7xl mx-auto px-6">

		<div class="flex items-center justify-between h-16">

			<!-- Logo -->
			<div class="flex items-center gap-2">
				<span class="text-2xl">♟️</span>
				<h1 class="text-white text-xl font-bold">
					Chess Tournament System
				</h1>
			</div>

			<!-- Navigation -->
			<div class="flex items-center gap-3">

				<a href="/"
					class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
					🏠 Home
				</a>

				{#if data.user?.role === "ADMIN"}

					<a href="/players"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						👤 Players
					</a>

					<a href="/tournaments"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						🏆 Tournaments
					</a>

					<a href="/registrations"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						📝 Registrations
					</a>

					<a href="/matches"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						♟ Matches
					</a>

					<a href="/rankings"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						🥇 Rankings
					</a>

				{:else if data.user?.role === "ORGANIZER"}

					<a href="/tournaments"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						🏆 Tournaments
					</a>

					<a href="/matches"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						♟ Matches
					</a>

					<a href="/rankings"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						🥇 Rankings
					</a>

				{:else if data.user?.role === "PLAYER"}

					<a href="/registrations"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						📝 Register
					</a>

					<a href="/matches"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						♟ Matches
					</a>

					<a href="/rankings"
						class="px-4 py-2 rounded-lg text-white hover:bg-blue-600 transition">
						🥇 Rankings
					</a>

				{/if}

			</div>

			<!-- User -->
			<div class="flex items-center gap-4">

				<div class="text-white text-sm text-right">
					<p class="font-semibold">{data.user?.name}</p>
					<p class="text-gray-300">{data.user?.role}</p>
				</div>

				<a
					href="/logout"
					class="bg-red-600 hover:bg-red-700 px-4 py-2 rounded-lg text-white font-medium transition">
					Logout
				</a>

			</div>

		</div>

	</div>
</nav>

<main class="max-w-7xl mx-auto p-8">
	{@render children()}
</main>