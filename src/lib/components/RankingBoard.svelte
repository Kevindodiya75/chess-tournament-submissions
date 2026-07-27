<script>
	// Standings are expected to be sorted: wins DESC, losses ASC, rating DESC
	let { standings = [] } = $props();

	// Calculate top 3
	let first = $derived(standings[0] || null);
	let second = $derived(standings[1] || null);
	let third = $derived(standings[2] || null);
</script>

<div class="ranking-board">
	{#if standings.length > 0}
		<!-- Top 3 Leader Cards -->
		<div class="top-ranks-summary">
			{#if first}
				<div class="rank-card first-place">
					<div class="rank-badge gold-badge">1st Place</div>
					<h3 class="player-name">{first.name}</h3>
					<div class="player-rating">Rating: {first.rating}</div>
					<div class="player-stats">{first.wins} wins &bull; {first.losses} losses</div>
				</div>
			{/if}

			{#if second}
				<div class="rank-card second-place">
					<div class="rank-badge silver-badge">2nd Place</div>
					<h3 class="player-name">{second.name}</h3>
					<div class="player-rating">Rating: {second.rating}</div>
					<div class="player-stats">{second.wins} wins &bull; {second.losses} losses</div>
				</div>
			{/if}

			{#if third}
				<div class="rank-card third-place">
					<div class="rank-badge bronze-badge">3rd Place</div>
					<h3 class="player-name">{third.name}</h3>
					<div class="player-rating">Rating: {third.rating}</div>
					<div class="player-stats">{third.wins} wins &bull; {third.losses} losses</div>
				</div>
			{/if}
		</div>

		<!-- Standings Table -->
		<div class="table-container">
			<table class="custom-table">
				<thead>
					<tr>
						<th>Rank</th>
						<th>Player</th>
						<th>Rating (ELO)</th>
						<th>Wins</th>
						<th>Losses</th>
						<th>Score</th>
					</tr>
				</thead>
				<tbody>
					{#each standings as player, index}
						<tr class:row-top3={index < 3}>
							<td class="rank-cell-text">
								<strong>#{index + 1}</strong>
							</td>
							<td class="player-cell">
								<span class="player-name-text">{player.name}</span>
							</td>
							<td>{player.rating}</td>
							<td class="wins-count">{player.wins}</td>
							<td class="losses-count">{player.losses}</td>
							<td class="score-cell">{player.wins} pts</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	{:else}
		<div class="no-standings">
			<p>No standings available. Enroll players and start rounds to view rankings.</p>
		</div>
	{/if}
</div>

<style>
	.ranking-board {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	/* Top 3 Summary Cards */
	.top-ranks-summary {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 1rem;
		margin-bottom: 0.5rem;
	}

	@media (max-width: 640px) {
		.top-ranks-summary {
			grid-template-columns: 1fr;
		}
	}

	.rank-card {
		background: var(--bg-secondary);
		border: 1px solid var(--border-color);
		border-radius: var(--radius-md);
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		box-shadow: var(--shadow-sm);
	}

	.rank-badge {
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.125rem 0.5rem;
		border-radius: var(--radius-sm);
		align-self: flex-start;
		margin-bottom: 0.25rem;
		text-transform: uppercase;
		letter-spacing: 0.05em;
	}

	.gold-badge {
		background-color: #fef3c7;
		color: #b45309;
		border: 1px solid #fde68a;
	}

	.silver-badge {
		background-color: #f1f5f9;
		color: #475569;
		border: 1px solid #e2e8f0;
	}

	.bronze-badge {
		background-color: #ffedd5;
		color: #c2410c;
		border: 1px solid #fed7aa;
	}

	.player-name {
		font-size: 1rem;
		font-weight: 600;
		color: var(--text-primary);
	}

	.player-rating {
		font-size: 0.8rem;
		color: var(--text-secondary);
	}

	.player-stats {
		font-size: 0.8rem;
		color: var(--text-muted);
		margin-top: 0.25rem;
	}

	/* Table Rank Text */
	.rank-cell-text {
		color: var(--text-secondary);
	}

	.row-top3 td {
		background-color: #f8fafc;
	}

	.player-cell {
		font-weight: 500;
	}

	.wins-count {
		color: var(--success);
		font-weight: 600;
	}

	.losses-count {
		color: var(--danger);
		font-weight: 600;
	}

	.score-cell {
		font-weight: 700;
		color: var(--primary);
	}

	.no-standings {
		text-align: center;
		padding: 2rem;
		color: var(--text-secondary);
	}
</style>
