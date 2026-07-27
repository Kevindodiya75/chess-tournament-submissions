<script>
	import favicon from '$lib/assets/favicon.svg';

	let { children } = $props();
</script>

<svelte:head>
	<link rel="icon" href={favicon} />
</svelte:head>

<nav style="background:#0d6efd; padding:15px;">
	<a href="/" style="color:white; margin-right:20px;">Home</a>
	<a href="/players" style="color:white; margin-right:20px;">Players</a>
	<a href="/tournaments" style="color:white; margin-right:20px;">Tournaments</a>
	<a href="/assign-players" style="color:white; margin-right:20px;">Assign Players</a>
	 <a href="/matches" style="color:white; margin-right:20px;">Matches</a>
</nav>

<div style="padding:20px;">
	{@render children()}
</div>