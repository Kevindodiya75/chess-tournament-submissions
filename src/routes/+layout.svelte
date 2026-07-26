<script>
	import favicon from '$lib/assets/favicon.svg';
	import '$lib/styles/app.css';

	let { children } = $props();
</script>

<svelte:head>
	<link rel="icon" href={favicon} />
	<title>Caissa | Chess Tournament Manager</title>
</svelte:head>

<div class="app-layout">
	<header class="main-nav">
		<div class="nav-container">
			<a href="/" class="logo">
				<span class="logo-symbol">♔</span>
				<span class="logo-text">CAISSA</span>
			</a>
			<nav class="nav-links">
				<a href="/" class="nav-link">Dashboard</a>
				<a href="/players" class="nav-link">Players</a>
				<a href="/tournaments" class="nav-link">Tournaments</a>
			</nav>
		</div>
	</header>

	<main class="app-main">
		{@render children()}
	</main>

	<footer class="app-footer">
		<div class="footer-content">
			<p>&copy; 2026 Caissa Chess Tournament Systems. Crafted for Excellence.</p>
		</div>
	</footer>
</div>

<style>
	.app-layout {
		min-height: 100vh;
		display: flex;
		flex-direction: column;
	}

	.main-nav {
		background: rgba(10, 11, 14, 0.8);
		backdrop-filter: blur(12px);
		-webkit-backdrop-filter: blur(12px);
		border-bottom: 1px solid var(--border-color);
		position: sticky;
		top: 0;
		z-index: 100;
	}

	.nav-container {
		max-width: 1200px;
		margin: 0 auto;
		padding: 1rem 1.5rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.logo {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-weight: 800;
		font-size: 1.4rem;
		letter-spacing: 0.1em;
		background: linear-gradient(135deg, var(--primary) 0%, #fff 100%);
		-webkit-background-clip: text;
		-webkit-text-fill-color: transparent;
	}

	.logo-symbol {
		font-size: 1.8rem;
		-webkit-text-fill-color: initial;
		color: var(--primary);
	}

	.nav-links {
		display: flex;
		gap: 1.75rem;
	}

	.nav-link {
		color: var(--text-secondary);
		font-weight: 500;
		font-size: 0.95rem;
		transition: color var(--transition-fast);
		position: relative;
		padding: 0.25rem 0;
	}

	.nav-link:hover {
		color: var(--text-primary);
	}

	.nav-link::after {
		content: '';
		position: absolute;
		bottom: 0;
		left: 0;
		width: 100%;
		height: 2px;
		background-color: var(--primary);
		transform: scaleX(0);
		transform-origin: right;
		transition: transform 0.25s ease-out;
	}

	.nav-link:hover::after {
		transform: scaleX(1);
		transform-origin: left;
	}

	.app-main {
		flex: 1;
	}

	.app-footer {
		background-color: var(--bg-secondary);
		border-top: 1px solid var(--border-color);
		padding: 1.5rem;
		text-align: center;
		font-size: 0.85rem;
		color: var(--text-muted);
	}
</style>
