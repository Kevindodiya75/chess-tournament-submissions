<script>
	import PlayerManager from './components/PlayerManager.svelte';
	import TournamentManager from './components/TournamentManager.svelte';

	let players = $state([]);
	let tournaments = $state([]);
</script>

<svelte:head>
	<title>Chess Tournament Manager</title>
	<meta
		name="description"
		content="A simple chess tournament management application"
	/>
</svelte:head>

<main class="page">
	<header class="hero">
		<div class="logo">♞</div>

		<div>
			<p class="application-label">
				Tournament Management System
			</p>

			<h1>Chess Tournament Manager</h1>

			<p class="hero-description">
				Manage players, tournaments, matches and final rankings.
			</p>
		</div>
	</header>

	<PlayerManager bind:players />

	<TournamentManager
		{players}
		bind:tournaments
	/>
</main>