<script>
	import { enhance } from '$app/forms';

	let { data, form } = $props();
</script>

<div class="app-container">
	<header class="app-header">
		<div>
			<h1 class="page-title">Championship Tournaments</h1>
			<p class="page-subtitle">Create, monitor, and manage active chess championships</p>
		</div>
	</header>

	{#if form?.createError}
		<div class="alert alert-error">
			<span>⚠️</span> {form.createError}
		</div>
	{/if}

	{#if form?.deleteError}
		<div class="alert alert-error">
			<span>⚠️</span> {form.deleteError}
		</div>
	{/if}

	<div class="grid-layout">
		<!-- Create Tournament Form -->
		<div class="glass-card form-card">
			<h2 class="section-title">Host New Tournament</h2>
			<form method="POST" action="?/create" use:enhance class="tournament-form">
				<div class="form-group">
					<label for="name" class="form-label">Championship Title</label>
					<input
						type="text"
						id="name"
						name="name"
						placeholder="e.g. Summer Grand Prix 2026"
						required
						class="form-input"
						value={form?.name || ''}
					/>
				</div>
				<button type="submit" class="btn btn-primary w-full">
					<span>🏆</span> Create Tournament
				</button>
			</form>
		</div>

		<!-- Tournaments Grid -->
		<div class="tournaments-list-section">
			<h2 class="section-title">Active & Past Tournaments ({data.tournaments.length})</h2>

			{#if data.tournaments.length === 0}
				<div class="glass-card empty-state">
					<p class="empty-text">No tournaments created yet. Set up a championship on the left!</p>
				</div>
			{:else}
				<div class="tournaments-grid">
					{#each data.tournaments as tournament (tournament.id)}
						<div class="glass-card tournament-card">
							<div class="card-header">
								<span class={`badge badge-${tournament.status}`}>
									{tournament.status}
								</span>
								<span class="created-date">
									{new Date(tournament.created_at).toLocaleDateString(undefined, {
										month: 'short',
										day: 'numeric'
									})}
								</span>
							</div>

							<div class="card-body">
								<h3 class="tournament-name">{tournament.name}</h3>
								<div class="player-count-display">
									<span class="count-icon">👥</span>
									<span class="count-value">{tournament.player_count}</span>
									<span class="count-label">enrolled</span>
								</div>
							</div>

							<div class="card-footer">
								<a href={`/tournaments/${tournament.id}`} class="btn btn-secondary btn-sm flex-1">
									Manage &rarr;
								</a>
								<form method="POST" action="?/delete" use:enhance class="delete-form">
									<input type="hidden" name="id" value={tournament.id} />
									<button type="submit" class="btn btn-danger btn-sm" onclick={(e) => {
										if (!confirm(`Are you sure you want to delete ${tournament.name}? This will delete all matches and standings!`)) {
											e.preventDefault();
										}
									}}>
										Delete
									</button>
								</form>
							</div>
						</div>
					{/each}
				</div>
			{/if}
		</div>
	</div>
</div>

<style>
	.grid-layout {
		display: grid;
		grid-template-columns: 1fr 2fr;
		gap: 2rem;
		align-items: start;
	}

	@media (max-width: 900px) {
		.grid-layout {
			grid-template-columns: 1fr;
		}
	}

	.section-title {
		font-size: 1.25rem;
		font-weight: 600;
		margin-bottom: 1.5rem;
		color: var(--text-primary);
		border-bottom: 1px solid var(--border-color);
		padding-bottom: 0.5rem;
	}

	.w-full {
		width: 100%;
	}

	/* Sticky Form Card */
	.form-card {
		position: sticky;
		top: 100px;
	}

	.tournament-form {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	/* Empty State */
	.empty-state {
		text-align: center;
		padding: 3rem;
	}

	.empty-text {
		color: var(--text-secondary);
	}

	/* Tournaments Grid */
	.tournaments-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}

	@media (max-width: 600px) {
		.tournaments-grid {
			grid-template-columns: 1fr;
		}
	}

	.tournament-card {
		display: flex;
		flex-direction: column;
		justify-content: space-between;
		gap: 1.5rem;
		padding: 1.25rem;
		height: 100%;
	}

	.card-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.created-date {
		font-size: 0.8rem;
		color: var(--text-muted);
	}

	.card-body {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.tournament-name {
		font-size: 1.2rem;
		font-weight: 700;
		color: var(--text-primary);
		line-height: 1.3;
	}

	.player-count-display {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		color: var(--text-secondary);
		font-size: 0.9rem;
	}

	.count-icon {
		font-size: 1rem;
	}

	.count-value {
		font-weight: 700;
		color: var(--primary);
	}

	.count-label {
		color: var(--text-muted);
	}

	.card-footer {
		display: flex;
		gap: 0.5rem;
		border-top: 1px solid var(--border-color);
		padding-top: 0.75rem;
	}

	.flex-1 {
		flex: 1;
	}

	.delete-form {
		display: inline-flex;
	}
</style>
