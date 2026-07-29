<script>
	import { onMount } from 'svelte';
	import { loadPlayers } from '$lib/playerStorage';
	import { loadMatches } from '$lib/matchStorage';

	let players = $state([]);
	let matches = $state([]);
	let leaderboard = $state([]);

	onMount(() => {
		players = loadPlayers();
		matches = loadMatches();
		computeLeaderboard();
	});

	function computeLeaderboard() {
		const stats = players.reduce((acc, player) => {
			acc[player.id] = { ...player, wins: 0, losses: 0, points: 0 };
			return acc;
		}, {});

		for (const match of matches) {
			if (stats[match.winner]) {
				stats[match.winner].wins += 1;
				stats[match.winner].points += 3;
			}
			if (stats[match.loser]) {
				stats[match.loser].losses += 1;
			}
		}

		leaderboard = Object.values(stats).sort((a, b) => b.points - a.points || b.wins - a.wins);
	}
</script>

<section class="page-shell">
	<header>
		<div>
			<h1>Rankings</h1>
			<p>View the top performers and leaderboard summary based on match results.</p>
		</div>
	</header>

	<div class="rank-grid">
		{#if leaderboard.length > 0}
			{#each leaderboard.slice(0, 3) as player, index}
				<article class="rank-card rank-{index + 1}">
					<div class="rank-position">#{index + 1}</div>
					<h2>{player.name}</h2>
					<p>{player.country}</p>
					<div class="stats">
						<span>{player.points} pts</span>
						<span>{player.wins} wins</span>
						<span>{player.losses} losses</span>
					</div>
				</article>
			{/each}
		{:else}
			<div class="empty-state">No ranking data available yet.</div>
		{/if}
	</div>

	<div class="table-shell">
		<div class="table-header">
			<div>Player</div>
			<div>Country</div>
			<div>Wins</div>
			<div>Losses</div>
			<div>Points</div>
		</div>

		{#each leaderboard as player}
			<div class="table-row">
				<div>{player.name}</div>
				<div>{player.country}</div>
				<div>{player.wins}</div>
				<div>{player.losses}</div>
				<div>{player.points}</div>
			</div>
		{/each}
	</div>
</section>

<style>
	.page-shell {
		display: grid;
		gap: 1.5rem;
	}

	header h1 {
		margin: 0;
		font-size: 2rem;
	}

	header p {
		margin: 0.5rem 0 0;
		color: #4b5563;
	}

	.rank-grid {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
		gap: 1rem;
	}

	.rank-card {
		padding: 1.5rem;
		border-radius: 1rem;
		background: #ffffff;
		box-shadow: 0 8px 20px rgba(15, 23, 42, 0.05);
		border: 1px solid transparent;
	}

	.rank-card h2 {
		margin: 0.75rem 0 0.25rem;
	}

	.rank-card p {
		margin: 0;
		color: #6b7280;
	}

	.rank-position {
		font-size: 1.5rem;
		font-weight: 800;
	}

	.rank-card.rank-1 {
		border-color: #f59e0b;
	}

	.rank-card.rank-2 {
		border-color: #6b7280;
	}

	.rank-card.rank-3 {
		border-color: #10b981;
	}

	.table-shell {
		border-radius: 1rem;
		background: #ffffff;
		overflow: hidden;
		box-shadow: 0 6px 18px rgba(15, 23, 42, 0.05);
	}

	.table-header,
	.table-row {
		display: grid;
		grid-template-columns: 2fr 1fr 1fr 1fr 1fr;
		gap: 0.75rem;
		padding: 1rem 1.25rem;
		align-items: center;
	}

	.table-header {
		font-size: 0.85rem;
		font-weight: 700;
		text-transform: uppercase;
		letter-spacing: 0.05em;
		background: #f3f4f6;
	}

	.table-row {
		border-top: 1px solid #e5e7eb;
	}

	.empty-state {
		padding: 2rem;
		border-radius: 1rem;
		background: #ffffff;
		box-shadow: 0 8px 20px rgba(15, 23, 42, 0.06);
		color: #4b5563;
	}

	.stats {
		display: flex;
		gap: 1rem;
		flex-wrap: wrap;
		margin-top: 1rem;
		color: #374151;
	}

	@media (max-width: 840px) {
		.rank-grid {
			grid-template-columns: 1fr;
		}
	}

	@media (max-width: 620px) {
		.table-header,
		.table-row {
			grid-template-columns: 1fr;
			padding: 1rem;
		}
		.table-row {
			grid-template-columns: 1fr;
			gap: 0.5rem;
		}
		.table-header {
			display: none;
		}
	}
</style>
