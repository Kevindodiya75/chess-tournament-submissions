<section class="home-panel">
	<div class="home-copy">
		<h1>Chess Tournament Management</h1>
		<p>Manage players, tournaments, matches, and rankings in a clean SvelteKit dashboard. Data is stored locally for a simple frontend-only experience.</p>
	</div>

	<div class="home-cards">
		<article class="card">
			<h2>Players</h2>
			<p>Create and update player profiles with rating and country data.</p>
	</article>
		<article class="card">
			<h2>Tournaments</h2>
			<p>Organize tournaments, register players, and keep event details in one place.</p>
	</article>
		<article class="card">
			<h2>Matches</h2>
			<p>Generate random pairings and record match results for tournament players.</p>
	</article>
		<article class="card">
			<h2>Rankings</h2>
			<p>View the top performers and ranking summary based on match results.</p>
	</article>
	</div>
</section>

<style>
	.home-panel {
		display: grid;
		gap: 2rem;
	}

	.home-copy {
		max-width: 720px;
	}

	h1 {
		font-size: clamp(2rem, 4vw, 3.25rem);
		margin: 0 0 1rem;
		line-height: 1.05;
	}

	p {
		margin: 0;
		font-size: 1rem;
		line-height: 1.75;
		color: #4b5563;
	}

	.home-cards {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 1rem;
	}

	.card {
		padding: 1.5rem;
		border-radius: 1rem;
		background: #ffffff;
		box-shadow: 0 8px 24px rgba(15, 23, 42, 0.05);
	}

	.card h2 {
		margin: 0 0 0.5rem;
		font-size: 1.1rem;
	}

	.card p {
		color: #6b7280;
	}

	@media (max-width: 640px) {
		.home-cards {
			grid-template-columns: 1fr;
		}
	}
</style>
