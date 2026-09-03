<script>
	import favicon from '$lib/assets/favicon.svg';
	import '../app.css';
	import { page } from '$app/state';

	let { children } = $props();
</script>

<svelte:head>
	<link rel="icon" href={favicon} />
	<title>Chess Tournament Manager</title>
</svelte:head>

<nav class="topnav">
	<a class="brand" href="/">♞ Chess Tournament Manager</a>
	<a href="/players" class:active={page.url.pathname.startsWith('/players')}>Players</a>
	<a href="/tournaments" class:active={page.url.pathname.startsWith('/tournaments')}
		>Tournaments</a
	>
</nav>

<div class="container">
	{@render children()}
</div>
