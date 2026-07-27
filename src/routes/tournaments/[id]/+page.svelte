<script>
	import { enhance } from '$app/forms';
	import RankingBoard from '$lib/components/RankingBoard.svelte';

	let { data, form } = $props();

	// Active tab state
	let activeTab = $state('standings'); // 'standings' or 'matches' or 'roster' (when not pending)
</script>

<div class="app-container">
	<!-- Navigation Breadcrumb -->
	<div class="breadcrumb">
		<a href="/tournaments" class="back-link">&larr; Back to Tournaments</a>
	</div>

	<!-- Tournament Header -->
	<header class="tournament-header glass-card">
		<div class="header-main">
			<div class="status-title-row">
				<span class={`badge badge-${data.tournament.status}`}>
					{data.tournament.status}
				</span>
				<h1 class="tournament-title">{data.tournament.name}</h1>
			</div>
			<p class="created-at-details">
				Created on {new Date(data.tournament.created_at).toLocaleDateString(undefined, {
					year: 'numeric',
					month: 'long',
					day: 'numeric'
				})}
			</p>
		</div>

		<!-- Control Buttons -->
		<div class="header-actions">
			{#if data.tournament.status === 'pending'}
				{#if data.enrolledPlayers.length < 2}
					<div class="helper-text-alert">
						⚠️ Add at least 2 players to start.
					</div>
				{:else}
					<form method="POST" action="?/playRound" use:enhance>
						<button type="submit" class="btn btn-primary">
							Start Tournament (Play Round 1)
						</button>
					</form>
				{/if}
			{:else if data.tournament.status === 'ongoing'}
				<div class="action-group-buttons">
					<form method="POST" action="?/playRound" use:enhance>
						<button type="submit" class="btn btn-primary">
							Simulate Next Round
						</button>
					</form>
					<form method="POST" action="?/complete" use:enhance>
						<button type="submit" class="btn btn-secondary">
							Complete Tournament
						</button>
					</form>
				</div>
			{/if}
		</div>
	</header>

	<!-- Feedback Errors -->
	{#if form?.error}
		<div class="alert alert-error">
			<span>⚠️</span> {form.error}
		</div>
	{/if}
	{#if form?.playError}
		<div class="alert alert-error">
			<span>⚠️</span> {form.playError}
		</div>
	{/if}

	<!-- Layout Main Content -->
	<div class="tournament-grid-layout">
		
		<!-- Left Sidebar: Roster Management (Dynamic depending on Status) -->
		<div class="roster-sidebar-container">
			{#if data.tournament.status === 'pending'}
				<!-- Roster management (Pending state) -->
				<div class="glass-card roster-management-card">
					<h2 class="section-title">Enrolled Players ({data.enrolledPlayers.length})</h2>
					
					{#if data.enrolledPlayers.length === 0}
						<p class="empty-roster-text">No players enrolled yet. Choose from the available list below.</p>
					{:else}
						<div class="enrolled-list-scroll">
							{#each data.enrolledPlayers as player (player.player_id)}
								<div class="enrolled-item">
									<div class="item-info">
										<span class="player-name">{player.name}</span>
										<span class="player-rating">({player.rating} ELO)</span>
									</div>
									<form method="POST" action="?/disenroll" use:enhance>
										<input type="hidden" name="playerId" value={player.player_id} />
										<button type="submit" class="btn-remove" title="Remove player">✕</button>
									</form>
								</div>
							{/each}
						</div>
					{/if}

					<h2 class="section-title mt-2">Available Players ({data.availablePlayers.length})</h2>
					{#if data.availablePlayers.length === 0}
						<p class="empty-roster-text">All players have been enrolled, or no players exist. Go to the <a href="/players" class="link-styled">Players</a> page to register more.</p>
					{:else}
						<div class="available-list-scroll">
							{#each data.availablePlayers as player (player.id)}
								<div class="available-item">
									<div class="item-info">
										<span class="player-name">{player.name}</span>
										<span class="player-rating">({player.rating} ELO)</span>
									</div>
									<form method="POST" action="?/enroll" use:enhance>
										<input type="hidden" name="playerId" value={player.id} />
										<button type="submit" class="btn btn-secondary btn-sm">Enlist</button>
									</form>
								</div>
							{/each}
						</div>
					{/if}
				</div>
			{:else}
				<!-- Static Roster list (Ongoing / Completed state) -->
				<div class="glass-card roster-management-card">
					<h2 class="section-title">Participant Roster ({data.enrolledPlayers.length})</h2>
					<div class="static-roster-list">
						{#each data.enrolledPlayers as player (player.player_id)}
							<div class="roster-item-static">
								<span class="roster-bullet">&bull;</span>
								<div class="roster-details">
									<span class="roster-name">{player.name}</span>
									<span class="roster-rating">ELO: {player.rating}</span>
								</div>
							</div>
						{/each}
					</div>
				</div>
			{/if}
		</div>

		<!-- Right Side: Content Area (Standings / Match History) -->
		<div class="content-tabs-area">
			<!-- Tab Navigation Headers -->
			<div class="tabs-header-bar">
				<button 
					class="tab-btn" 
					class:active={activeTab === 'standings'} 
					onclick={() => activeTab = 'standings'}
				>
					Standings & Podium
				</button>
				<button 
					class="tab-btn" 
					class:active={activeTab === 'matches'} 
					onclick={() => activeTab = 'matches'}
				>
					Matches by Round
				</button>
			</div>

			<!-- Tab Body Content -->
			<div class="tab-body-wrapper">
				{#if activeTab === 'standings'}
					<div class="glass-card">
						<h2 class="tab-section-title">Standings</h2>
						<RankingBoard standings={data.enrolledPlayers} />
					</div>
				{:else if activeTab === 'matches'}
					<div class="matches-tab-section">
						{#if Object.keys(data.matchesByRound).length === 0}
							<div class="glass-card empty-matches-state">
								<p>No matches generated yet. Start the tournament to see pairings.</p>
							</div>
						{:else}
							<div class="rounds-container-vertical">
								{#each Object.keys(data.matchesByRound).sort((a, b) => b - a) as round}
									<div class="glass-card round-card-wrapper">
										<div class="round-header-details">
											<span class="round-badge-indicator">Round {round}</span>
											<span class="matches-count-label">{data.matchesByRound[round].length} Pairings</span>
										</div>

										<div class="round-matches-list">
											{#each data.matchesByRound[round] as match (match.id)}
												<div class="match-row-item">
													<!-- Player 1 -->
													<div class="player-block p1" class:winner={match.winner_id === match.player1_id}>
														<span class="player-txt-name">{match.player1_name}</span>
														<span class="player-txt-elo">({match.player1_rating})</span>
														{#if match.winner_id === match.player1_id}
															<span class="winner-label" title="Winner">(Winner)</span>
														{/if}
													</div>

													<!-- VS separator -->
													<div class="vs-separator">
														<span>vs</span>
													</div>

													<!-- Player 2 -->
													{#if match.player2_id}
														<div class="player-block p2" class:winner={match.winner_id === match.player2_id}>
															<span class="player-txt-name">{match.player2_name}</span>
															<span class="player-txt-elo">({match.player2_rating})</span>
															{#if match.winner_id === match.player2_id}
																<span class="winner-label" title="Winner">(Winner)</span>
															{/if}
														</div>
													{:else}
														<!-- Bye Round -->
														<div class="player-block bye-block">
															<span class="player-txt-name italic">BYE ROUND</span>
															<span class="bye-label">+1 Win</span>
														</div>
													{/if}
												</div>
											{/each}
										</div>
									</div>
								{/each}
							</div>
						{/if}
					</div>
				{/if}
			</div>
		</div>

	</div>
</div>

<style>
	.breadcrumb {
		margin-bottom: 1.25rem;
	}

	.back-link {
		color: var(--text-secondary);
		font-weight: 500;
		font-size: 0.9rem;
		transition: color var(--transition-fast);
	}
	.back-link:hover {
		color: var(--primary);
	}

	/* Tournament Header */
	.tournament-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 1.5rem;
		margin-bottom: 2rem;
		gap: 1.5rem;
	}

	@media (max-width: 768px) {
		.tournament-header {
			flex-direction: column;
			align-items: flex-start;
		}
	}

	.header-main {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.status-title-row {
		display: flex;
		align-items: center;
		gap: 1rem;
		flex-wrap: wrap;
	}

	.tournament-title {
		font-size: 1.75rem;
		font-weight: 800;
		background: linear-gradient(135deg, #fff 0%, #cbd5e1 100%);
		-webkit-background-clip: text;
		-webkit-text-fill-color: transparent;
	}

	.created-at-details {
		font-size: 0.85rem;
		color: var(--text-muted);
	}

	.helper-text-alert {
		font-size: 0.9rem;
		color: var(--text-secondary);
		background-color: rgba(255, 255, 255, 0.03);
		padding: 0.5rem 1rem;
		border-radius: var(--radius-md);
		border: 1px dashed var(--border-color);
	}

	.action-group-buttons {
		display: flex;
		gap: 0.75rem;
	}

	/* Grid Layout */
	.tournament-grid-layout {
		display: grid;
		grid-template-columns: 1fr 2fr;
		gap: 2rem;
		align-items: start;
	}

	@media (max-width: 992px) {
		.tournament-grid-layout {
			grid-template-columns: 1fr;
		}
	}

	/* Roster Sidebar */
	.roster-management-card {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.mt-2 {
		margin-top: 1.5rem;
	}

	.empty-roster-text {
		color: var(--text-muted);
		font-size: 0.875rem;
		line-height: 1.5;
	}

	.link-styled {
		color: var(--primary);
		text-decoration: underline;
	}

	.enrolled-list-scroll, .available-list-scroll {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		max-height: 250px;
		overflow-y: auto;
		padding-right: 0.25rem;
	}

	.enrolled-item, .available-item {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.6rem 0.8rem;
		background: rgba(255, 255, 255, 0.02);
		border: 1px solid var(--border-color);
		border-radius: var(--radius-sm);
	}

	.item-info {
		display: flex;
		flex-direction: column;
	}

	.player-name {
		font-weight: 600;
		font-size: 0.9rem;
	}

	.player-rating {
		font-size: 0.75rem;
		color: var(--text-muted);
	}

	.btn-remove {
		background: transparent;
		color: var(--text-muted);
		border: none;
		font-size: 1rem;
		cursor: pointer;
		padding: 0.25rem;
		transition: color var(--transition-fast);
	}
	.btn-remove:hover {
		color: var(--danger);
	}

	/* Static Roster list */
	.static-roster-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.roster-item-static {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		padding: 0.5rem 0;
		border-bottom: 1px solid rgba(255, 255, 255, 0.03);
	}

	.roster-item-static:last-child {
		border-bottom: none;
	}

	.roster-bullet {
		color: var(--primary);
		font-size: 1.25rem;
	}

	.roster-details {
		display: flex;
		flex-direction: column;
	}

	.roster-name {
		font-weight: 600;
		font-size: 0.95rem;
	}

	.roster-rating {
		font-size: 0.8rem;
		color: var(--text-muted);
	}

	/* Tabs Area */
	.content-tabs-area {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.tabs-header-bar {
		display: flex;
		gap: 0.5rem;
		border-bottom: 1px solid var(--border-color);
		padding-bottom: 0.5rem;
	}

	.tab-btn {
		background: transparent;
		border: none;
		color: var(--text-secondary);
		padding: 0.6rem 1.25rem;
		font-weight: 600;
		font-size: 0.95rem;
		font-family: var(--font-main);
		cursor: pointer;
		border-radius: var(--radius-md);
		transition: all var(--transition-fast);
	}

	.tab-btn:hover {
		background: rgba(255, 255, 255, 0.03);
		color: var(--text-primary);
	}

	.tab-btn.active {
		background: rgba(212, 175, 55, 0.15);
		color: var(--primary);
		box-shadow: inset 0 0 0 1px rgba(212, 175, 55, 0.25);
	}

	.tab-section-title {
		font-size: 1.25rem;
		font-weight: 600;
		margin-bottom: 1.5rem;
		border-bottom: 1px solid var(--border-color);
		padding-bottom: 0.5rem;
	}

	/* Rounds / Matches list styles */
	.empty-matches-state {
		text-align: center;
		padding: 3rem;
		color: var(--text-secondary);
	}

	.rounds-container-vertical {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	.round-card-wrapper {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.round-header-details {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-bottom: 1px solid var(--border-color);
		padding-bottom: 0.75rem;
	}

	.round-badge-indicator {
		font-weight: 800;
		color: var(--primary);
		text-transform: uppercase;
		font-size: 1rem;
		letter-spacing: 0.05em;
	}

	.matches-count-label {
		font-size: 0.8rem;
		color: var(--text-muted);
	}

	.round-matches-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.match-row-item {
		display: grid;
		grid-template-columns: 5fr 1fr 5fr;
		align-items: center;
		background: rgba(255, 255, 255, 0.01);
		border: 1px solid rgba(255, 255, 255, 0.03);
		border-radius: var(--radius-md);
		padding: 0.8rem 1.25rem;
		transition: border-color var(--transition-fast);
	}

	.match-row-item:hover {
		border-color: rgba(255, 255, 255, 0.08);
	}

	.player-block {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.95rem;
	}

	.player-block.p1 {
		justify-content: flex-end;
		text-align: right;
	}

	.player-block.p2 {
		justify-content: flex-start;
		text-align: left;
	}

	.player-txt-name {
		font-weight: 600;
	}

	.player-txt-elo {
		font-size: 0.8rem;
		color: var(--text-muted);
	}

	.winner-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: var(--primary);
		margin-left: 0.25rem;
	}

	.player-block.winner {
		color: var(--primary);
	}

	.vs-separator {
		display: flex;
		justify-content: center;
		color: var(--text-muted);
		font-size: 0.8rem;
		font-weight: 700;
		text-transform: uppercase;
	}

	.bye-block {
		color: var(--text-secondary);
	}

	.italic {
		font-style: italic;
	}

	.bye-label {
		font-size: 0.75rem;
		font-weight: 700;
		background: rgba(16, 185, 129, 0.15);
		color: var(--success);
		padding: 0.1rem 0.4rem;
		border-radius: 4px;
	}
</style>
