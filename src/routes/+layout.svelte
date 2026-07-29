<script>
	import favicon from '$lib/assets/favicon.svg';

	let { children } = $props();

	const navLinks = [
		{ href: '/', label: 'Home' },
		{ href: '/players', label: 'Players' },
		{ href: '/tournaments', label: 'Tournaments' },
		{ href: '/matches', label: 'Matches' },
		{ href: '/rankings', label: 'Rankings' }
	];
</script>

<svelte:head>
	<link rel="icon" href={favicon} />
	<title>Chess Tournament Management</title>
</svelte:head>

<div class="app-shell">
	<header class="topbar">
		<div class="brand">
			<div class="brand-title">Chess Tournament</div>
			<div class="brand-subtitle">Management System</div>
		</div>

		<nav class="nav-links">
			{#each navLinks as link}
				<a href={link.href} class="nav-link">{link.label}</a>
			{/each}
		</nav>
	</header>

	<main class="content">{@render children()}</main>

	<footer class="site-footer">
		<span>Built with SvelteKit · LocalStorage-based management</span>
	</footer>
</div>

<style>
	:global(body) {
		margin: 0;
		font-family: Inter, system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
		background: #f5f7fb;
		color: #1f2937;
	}

	.app-shell {
		display: flex;
		flex-direction: column;
		min-height: 100vh;
	}

	.topbar {
		display: flex;
		flex-wrap: wrap;
		justify-content: space-between;
		align-items: center;
		padding: 1.5rem 2rem;
		background: #ffffff;
		border-bottom: 1px solid #e5e7eb;
		box-shadow: 0 2px 12px rgba(15, 23, 42, 0.04);
	}

	.brand {
		display: flex;
		flex-direction: column;
	}

	.brand-title {
		font-size: 1.25rem;
		font-weight: 700;
	}

	.brand-subtitle {
		font-size: 0.875rem;
		color: #6b7280;
	}

	.nav-links {
		display: flex;
		flex-wrap: wrap;
		gap: 0.75rem;
	}

	.nav-link {
		padding: 0.6rem 1rem;
		border-radius: 999px;
		text-decoration: none;
		font-weight: 600;
		color: #374151;
		background: #f3f4f6;
		transition: background 0.2s ease, color 0.2s ease;
	}

	.nav-link:hover,
	.nav-link:focus-visible {
		background: #e5e7eb;
		color: #111827;
	}

	.content {
		flex: 1;
		padding: 2rem;
		max-width: 1200px;
		margin: 0 auto;
	}

	.site-footer {
		padding: 1rem 2rem;
		font-size: 0.9rem;
		color: #6b7280;
		text-align: center;
		background: #ffffff;
		border-top: 1px solid #e5e7eb;
	}

	@media (max-width: 640px) {
		.topbar {
			padding: 1rem;
		}

		.content {
			padding: 1rem;
		}

		.nav-link {
			padding: 0.55rem 0.85rem;
		}
	}
</style>
