<script>
	// Standings are expected to be sorted: wins DESC, losses ASC, rating DESC
	let { standings = [] } = $props();

	// Calculate top 3 for the podium
	let first = $derived(standings[0] || null);
	let second = $derived(standings[1] || null);
	let third = $derived(standings[2] || null);
</script>

<div class="ranking-board">
	{#if standings.length > 0}
		<!-- Visual Podium -->
		<div class="podium-container">
			<!-- 2nd Place -->
			<div class="podium-step step-2" class:visible={second}>
				{#if second}
					<div class="podium-player">
						<span class="medal medal-silver">🥈</span>
						<span class="podium-name">{second.name}</span>
						<span class="podium-stats">{second.wins}W - {second.losses}L</span>
					</div>
					<div class="podium-block block-silver">
						<span class="rank-number">2</span>
					</div>
				{/if}
			</div>

			<!-- 1st Place -->
			<div class="podium-step step-1" class:visible={first}>
				{#if first}
					<div class="podium-player">
						<span class="medal medal-gold">👑</span>
						<span class="podium-name">{first.name}</span>
						<span class="podium-stats">{first.wins}W - {first.losses}L</span>
					</div>
					<div class="podium-block block-gold">
						<span class="rank-number">1</span>
					</div>
				{/if}
			</div>

			<!-- 3rd Place -->
			<div class="podium-step step-3" class:visible={third}>
				{#if third}
					<div class="podium-player">
						<span class="medal medal-bronze">🥉</span>
						<span class="podium-name">{third.name}</span>
						<span class="podium-stats">{third.wins}W - {third.losses}L</span>
					</div>
					<div class="podium-block block-bronze">
						<span class="rank-number">3</span>
					</div>
				{/if}
			</div>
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
							<td>
								<span class={`rank-badge rank-${index + 1}`}>
									{index + 1}
								</span>
							</td>
							<td class="player-cell">
								<span class="player-icon">{index === 0 ? '🏆' : '♟'}</span>
								<span class="player-name">{player.name}</span>
							</td>
							<td>{player.rating}</td>
							<td class="wins-count">{player.wins}</td>
							<td class="losses-count">{player.losses}</td>
							<td class="score-cell">{player.wins * 1} pts</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	{:else}
		<div class="no-standings">
			<p>No players enrolled yet. Enroll players to generate standings.</p>
		</div>
	{/if}
</div>

<style>
	.ranking-board {
		display: flex;
		flex-direction: column;
		gap: 2rem;
	}

	/* Podium Styles */
	.podium-container {
		display: flex;
		align-items: flex-end;
		justify-content: center;
		gap: 1rem;
		padding: 2rem 0;
		min-height: 250px;
		border-bottom: 1px solid var(--border-color);
	}

	.podium-step {
		display: flex;
		flex-direction: column;
		align-items: center;
		width: 120px;
		opacity: 0;
		transform: translateY(20px);
		transition: opacity 0.5s ease, transform 0.5s cubic-bezier(0.16, 1, 0.3, 1);
	}

	.podium-step.visible {
		opacity: 1;
		transform: translateY(0);
	}

	.podium-player {
		display: flex;
		flex-direction: column;
		align-items: center;
		margin-bottom: 0.75rem;
		text-align: center;
	}

	.medal {
		font-size: 2rem;
		line-height: 1;
		margin-bottom: 0.25rem;
		filter: drop-shadow(0 2px 8px rgba(0, 0, 0, 0.4));
	}

	.podium-name {
		font-weight: 700;
		font-size: 0.95rem;
		color: var(--text-primary);
		max-width: 110px;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.podium-stats {
		font-size: 0.8rem;
		font-weight: 500;
		color: var(--text-secondary);
	}

	.podium-block {
		width: 100%;
		display: flex;
		align-items: center;
		justify-content: center;
		border-radius: var(--radius-sm) var(--radius-sm) 0 0;
		box-shadow: var(--shadow-sm);
		position: relative;
		overflow: hidden;
	}

	.podium-block::after {
		content: '';
		position: absolute;
		top: 0;
		left: 0;
		right: 0;
		height: 3px;
		background: rgba(255, 255, 255, 0.2);
	}

	.rank-number {
		font-size: 2rem;
		font-weight: 800;
		color: rgba(255, 255, 255, 0.15);
	}

	/* Block Heights & Colors */
	.step-2 {
		transition-delay: 0.2s;
	}
	.block-silver {
		height: 100px;
		background: linear-gradient(180deg, rgba(192, 192, 192, 0.2) 0%, rgba(192, 192, 192, 0.05) 100%);
		border: 1px solid rgba(192, 192, 192, 0.3);
		border-bottom: none;
	}
	.block-silver .rank-number {
		color: rgba(192, 192, 192, 0.3);
	}

	.step-1 {
		transition-delay: 0s;
	}
	.block-gold {
		height: 140px;
		background: linear-gradient(180deg, rgba(255, 215, 0, 0.25) 0%, rgba(255, 215, 0, 0.05) 100%);
		border: 1px solid rgba(255, 215, 0, 0.35);
		border-bottom: none;
	}
	.block-gold .rank-number {
		color: rgba(255, 215, 0, 0.3);
	}

	.step-3 {
		transition-delay: 0.4s;
	}
	.block-bronze {
		height: 70px;
		background: linear-gradient(180deg, rgba(205, 127, 50, 0.15) 0%, rgba(205, 127, 50, 0.03) 100%);
		border: 1px solid rgba(205, 127, 50, 0.25);
		border-bottom: none;
	}
	.block-bronze .rank-number {
		color: rgba(205, 127, 50, 0.25);
	}

	/* Table Rank Badges */
	.rank-badge {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		width: 1.75rem;
		height: 1.75rem;
		border-radius: 50%;
		font-weight: 700;
		font-size: 0.85rem;
		color: var(--text-secondary);
		background-color: var(--bg-tertiary);
		border: 1px solid var(--border-color);
	}

	.rank-1 {
		background: rgba(255, 215, 0, 0.2);
		border-color: var(--accent-gold);
		color: var(--accent-gold);
	}

	.rank-2 {
		background: rgba(192, 192, 192, 0.2);
		border-color: var(--accent-silver);
		color: var(--accent-silver);
	}

	.rank-3 {
		background: rgba(205, 127, 50, 0.2);
		border-color: var(--accent-bronze);
		color: var(--accent-bronze);
	}

	.row-top3 td {
		background-color: rgba(255, 255, 255, 0.01);
	}

	.player-cell {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.player-icon {
		font-size: 1.1rem;
	}

	.player-name {
		font-weight: 600;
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
