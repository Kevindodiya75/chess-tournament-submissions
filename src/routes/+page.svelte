<script>
	let { data } = $props();
</script>

<div class="app-container">
	<!-- Hero Section -->
	<section class="hero-section glass-card">
		<div class="hero-left">
			<h1 class="hero-title">Welcome to Caissa</h1>
			<p class="hero-subtitle">
				The ultimate Chess Tournament Management System. Organize, pair, and simulate championship matches with standard Elo ratings.
			</p>
			<div class="hero-buttons">
				<a href="/tournaments" class="btn btn-primary">Manage Tournaments</a>
				<a href="/players" class="btn btn-secondary">View Grandmasters</a>
			</div>
		</div>
		<div class="hero-right">
			<span class="king-graphic">♔</span>
		</div>
	</section>

	<!-- Quick Stats Panel -->
	<section class="stats-panel-section">
		<div class="grid-3">
			<div class="glass-card stat-card">
				<div class="stat-icon-wrapper gold-accent">♟</div>
				<div class="stat-details">
					<span class="stat-label">Registered Players</span>
					<span class="stat-value">{data.stats.playersCount}</span>
				</div>
			</div>
			
			<div class="glass-card stat-card">
				<div class="stat-icon-wrapper info-accent">🏆</div>
				<div class="stat-details">
					<span class="stat-label">Active Tournaments</span>
					<span class="stat-value">{data.stats.ongoingCount}</span>
				</div>
			</div>

			<div class="glass-card stat-card">
				<div class="stat-icon-wrapper success-accent">🏁</div>
				<div class="stat-details">
					<span class="stat-label">Completed Tournaments</span>
					<span class="stat-value">{data.stats.completedCount}</span>
				</div>
			</div>
		</div>
	</section>

	<!-- Two Column Content Panel -->
	<div class="grid-2 dashboard-grid">
		<!-- Left: Global Rankings (Podium Style) -->
		<div class="glass-card ranking-panel">
			<h2 class="section-title">Global Leaderboard (Top 5 ELO)</h2>
			{#if data.topPlayers.length === 0}
				<p class="empty-text">No players registered. Go to the <a href="/players" class="link-highlight">Players page</a> to register participants.</p>
			{:else}
				<div class="leaderboard-list">
					{#each data.topPlayers as player, index}
						<div class="leaderboard-item" class:rank-top-3={index < 3}>
							<div class="leaderboard-rank-col">
								<span class={`leaderboard-rank badge-rank-${index + 1}`}>
									{index + 1}
								</span>
							</div>
							<div class="leaderboard-info-col">
								<span class="player-name">{player.name}</span>
							</div>
							<div class="leaderboard-rating-col">
								<span class="rating-badge">ELO {player.rating}</span>
							</div>
						</div>
					{/each}
				</div>
			{/if}
		</div>

		<!-- Right: Recent Tournaments -->
		<div class="glass-card recent-tournaments-panel">
			<h2 class="section-title">Recent Tournaments</h2>
			{#if data.recentTournaments.length === 0}
				<p class="empty-text">No tournaments created yet. Go to <a href="/tournaments" class="link-highlight">Tournaments page</a> to host one.</p>
			{:else}
				<div class="recent-list">
					{#each data.recentTournaments as tournament}
						<div class="recent-item">
							<div class="recent-item-header">
								<h3 class="recent-name">{tournament.name}</h3>
								<span class={`badge badge-${tournament.status}`}>
									{tournament.status}
								</span>
							</div>
							<div class="recent-item-meta">
								<span>{tournament.player_count} Players</span>
								<a href={`/tournaments/${tournament.id}`} class="btn-link">Manage &rarr;</a>
							</div>
						</div>
					{/each}
				</div>
			{/if}
		</div>
	</div>
</div>

<style>
	/* Hero Section */
	.hero-section {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 2.5rem;
		margin-bottom: 2rem;
		background: var(--bg-secondary);
		border: 1px solid var(--border-color);
		border-radius: var(--radius-lg);
		box-shadow: var(--shadow-sm);
	}

	.hero-left {
		flex: 2;
	}

	.hero-title {
		font-size: 2.25rem;
		font-weight: 700;
		line-height: 1.2;
		margin-bottom: 0.75rem;
		color: var(--text-primary);
	}

	.hero-subtitle {
		font-size: 1rem;
		color: var(--text-secondary);
		margin-bottom: 1.5rem;
		max-width: 580px;
		line-height: 1.5;
	}

	.hero-buttons {
		display: flex;
		gap: 1rem;
	}

	.hero-right {
		display: none;
	}

	/* Stats Panel */
	.stats-panel-section {
		margin-bottom: 2.5rem;
	}

	.stat-card {
		display: flex;
		align-items: center;
		gap: 1.25rem;
		padding: 1.25rem 1.5rem;
	}

	.stat-icon-wrapper {
		width: 3.25rem;
		height: 3.25rem;
		border-radius: var(--radius-md);
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 1.5rem;
		background: rgba(255, 255, 255, 0.02);
		border: 1px solid var(--border-color);
	}

	.gold-accent {
		color: var(--primary);
		border-color: rgba(212, 175, 55, 0.2);
		background: rgba(212, 175, 55, 0.05);
	}

	.info-accent {
		color: var(--info);
		border-color: rgba(59, 130, 246, 0.2);
		background: rgba(59, 130, 246, 0.05);
	}

	.success-accent {
		color: var(--success);
		border-color: rgba(16, 185, 129, 0.2);
		background: rgba(16, 185, 129, 0.05);
	}

	.stat-details {
		display: flex;
		flex-direction: column;
	}

	.stat-label {
		font-size: 0.85rem;
		color: var(--text-muted);
		font-weight: 500;
		text-transform: uppercase;
		letter-spacing: 0.05em;
	}

	.stat-value {
		font-size: 1.75rem;
		font-weight: 800;
		color: var(--text-primary);
		line-height: 1.2;
	}

	/* Section Title */
	.section-title {
		font-size: 1.25rem;
		font-weight: 600;
		margin-bottom: 1.5rem;
		border-bottom: 1px solid var(--border-color);
		padding-bottom: 0.5rem;
	}

	.empty-text {
		color: var(--text-muted);
		font-size: 0.9rem;
	}

	.link-highlight {
		color: var(--primary);
		text-decoration: underline;
	}

	/* Leaderboard List */
	.leaderboard-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.leaderboard-item {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0.75rem 1rem;
		background: rgba(255, 255, 255, 0.01);
		border: 1px solid var(--border-color);
		border-radius: var(--radius-md);
		transition: transform var(--transition-fast), border-color var(--transition-fast);
	}

	.leaderboard-item:hover {
		transform: translateX(4px);
		border-color: rgba(255, 255, 255, 0.08);
	}

	.leaderboard-rank-col {
		width: 2.25rem;
	}

	.leaderboard-rank {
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

	.badge-rank-1 {
		background: rgba(255, 215, 0, 0.2);
		border-color: var(--accent-gold);
		color: var(--accent-gold);
	}

	.badge-rank-2 {
		background: rgba(192, 192, 192, 0.2);
		border-color: var(--accent-silver);
		color: var(--accent-silver);
	}

	.badge-rank-3 {
		background: rgba(205, 127, 50, 0.2);
		border-color: var(--accent-bronze);
		color: var(--accent-bronze);
	}

	.leaderboard-info-col {
		flex: 1;
		font-weight: 600;
	}

	.leaderboard-rating-col {
		font-weight: 700;
	}

	.rating-badge {
		background-color: var(--bg-tertiary);
		color: var(--primary);
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		font-size: 0.8rem;
		border: 1px solid rgba(212, 175, 55, 0.15);
	}

	/* Recent Tournaments */
	.recent-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.recent-item {
		padding: 1rem;
		background: rgba(255, 255, 255, 0.01);
		border: 1px solid var(--border-color);
		border-radius: var(--radius-md);
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.recent-item-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.recent-name {
		font-size: 1.05rem;
		font-weight: 700;
		color: var(--text-primary);
	}

	.recent-item-meta {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.85rem;
		color: var(--text-muted);
	}

	.btn-link {
		color: var(--primary);
		font-weight: 600;
		transition: color var(--transition-fast);
	}

	.btn-link:hover {
		color: var(--primary-hover);
	}
</style>
