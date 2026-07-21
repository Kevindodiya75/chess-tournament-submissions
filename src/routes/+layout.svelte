<script>
	import './layout.css';
	import favicon from '$lib/assets/favicon.svg';

	let { children } = $props();
</script>

<svelte:head>
	<title>Chess Tournament Management System</title>
	<link rel="icon" href={favicon} />
</svelte:head>

<header class="navbar">

	<div class="logo">

		<div class="logo-icon">
			♞
		</div>

		<div>
			<h2>Chess Tournament</h2>
			<p>Management System</p>
		</div>

	</div>

	<nav>

		<a href="/">🏠 Home</a>

		<a href="/dashboard">📊 Dashboard</a>

		<a href="/players">👤 Players</a>

		<a href="/tournaments">🏆 Tournaments</a>

		<a href="/tournament-players">👥 Tournament Players</a>

		<a href="/matches">⚔ Matches</a>

		<a href="/rankings">🥇 Rankings</a>

	</nav>

</header>

<main>

	{@render children()}

</main>

<footer>

	<div>

		♟ © 2026 Chess Tournament Management System

	</div>

	<div>

		Plan • Play • Compete • Win 👑

	</div>

</footer>