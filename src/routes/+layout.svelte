<script>
	import { page } from '$app/stores';
	let { children } = $props();

	const links = [
		{ href: '/', label: 'Home' },
		{ href: '/players', label: 'Players' },
		{ href: '/tournaments', label: 'Tournaments' }
	];
</script>

<div class="shell">
	<nav class="topnav">
		<a href="/" class="logo">♔ Chess TM</a>
		<div class="links">
			{#each links as l}
				<a href={l.href} class:active={$page.url.pathname === l.href}>{l.label}</a>
			{/each}
		</div>
	</nav>

	<main>
		{@render children()}
	</main>
</div>

<style>
	:global(*, *::before, *::after) { box-sizing: border-box; }

	:global(body) {
		margin: 0;
		font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
		background: #f9fafb;
		color: #111827;
	}

	:global(h1, h2, h3) { margin: 0 0 6px; }
	:global(input, select, button) { font-family: inherit; }

	.shell {
		min-height: 100vh;
		display: flex;
		flex-direction: column;
	}

	.topnav {
		background: #1e293b;
		padding: 0 24px;
		height: 54px;
		display: flex;
		align-items: center;
		justify-content: space-between;
		position: sticky;
		top: 0;
		z-index: 50;
	}

	.logo {
		color: #fff;
		text-decoration: none;
		font-weight: 700;
		font-size: 1.05rem;
	}

	.links {
		display: flex;
		gap: 4px;
	}

	.links a {
		color: #94a3b8;
		text-decoration: none;
		padding: 6px 12px;
		border-radius: 6px;
		font-size: 0.88rem;
		transition: background 0.15s, color 0.15s;
	}

	.links a:hover { color: #fff; background: rgba(255,255,255,0.08); }
	.links a.active { color: #fff; background: rgba(255,255,255,0.13); }

	main {
		flex: 1;
		max-width: 1100px;
		width: 100%;
		margin: 0 auto;
		padding: 32px 24px;
	}
</style>
