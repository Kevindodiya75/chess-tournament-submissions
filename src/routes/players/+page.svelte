<script>
	import { enhance } from '$app/forms';

	let { data, form } = $props();

	// State for inline editing
	let editingId = $state(null);
	let editName = $state('');
	let editRating = $state(1200);

	function startEdit(player) {
		editingId = player.id;
		editName = player.name;
		editRating = player.rating;
	}

	function cancelEdit() {
		editingId = null;
	}
</script>

<div class="app-container">
	<header class="app-header">
		<div>
			<h1 class="page-title">Grandmasters & Players</h1>
			<p class="page-subtitle">Manage tournament participants and their ratings</p>
		</div>
	</header>

	{#if form?.createError}
		<div class="alert alert-error">
			<span>⚠️</span> {form.createError}
		</div>
	{/if}

	{#if form?.updateError}
		<div class="alert alert-error">
			<span>⚠️</span> {form.updateError}
		</div>
	{/if}

	{#if form?.deleteError}
		<div class="alert alert-error">
			<span>⚠️</span> {form.deleteError}
		</div>
	{/if}

	<div class="grid-layout">
		<!-- Add Player Form -->
		<div class="glass-card form-card">
			<h2 class="section-title">Register New Player</h2>
			<form method="POST" action="?/create" use:enhance class="player-form">
				<div class="form-group">
					<label for="name" class="form-label">Full Name</label>
					<input
						type="text"
						id="name"
						name="name"
						placeholder="e.g. Magnus Carlsen"
						required
						class="form-input"
						value={form?.name || ''}
					/>
				</div>
				<div class="form-group">
					<label for="rating" class="form-label">Initial Rating (ELO)</label>
					<input
						type="number"
						id="rating"
						name="rating"
						min="100"
						max="3500"
						placeholder="1200"
						class="form-input"
						value={form?.rating || 1200}
					/>
				</div>
				<button type="submit" class="btn btn-primary w-full">
					<span>👤+</span> Register Player
				</button>
			</form>
		</div>

		<!-- Players List -->
		<div class="players-list-section">
			<h2 class="section-title">Registered Players ({data.players.length})</h2>

			{#if data.players.length === 0}
				<div class="glass-card empty-state">
					<p class="empty-text">No players registered yet. Create one on the left to get started!</p>
				</div>
			{:else}
				<div class="cards-grid">
					{#each data.players as player (player.id)}
						<div class="glass-card player-card" class:editing={editingId === player.id}>
							{#if editingId === player.id}
								<!-- Edit Mode Form -->
								<form method="POST" action="?/update" use:enhance={() => {
									return ({ result }) => {
										if (result.type === 'success' || (result.type === 'redirect')) {
											editingId = null;
										}
									};
								}} class="edit-form">
									<input type="hidden" name="id" value={player.id} />
									<div class="form-group">
										<label for={`edit-name-${player.id}`} class="form-label">Name</label>
										<input
											type="text"
											id={`edit-name-${player.id}`}
											name="name"
											bind:value={editName}
											required
											class="form-input"
										/>
									</div>
									<div class="form-group">
										<label for={`edit-rating-${player.id}`} class="form-label">Rating</label>
										<input
											type="number"
											id={`edit-rating-${player.id}`}
											name="rating"
											bind:value={editRating}
											min="100"
											max="3500"
											required
											class="form-input"
										/>
									</div>
									<div class="button-row">
										<button type="submit" class="btn btn-primary btn-sm">Save</button>
										<button type="button" class="btn btn-secondary btn-sm" onclick={cancelEdit}>Cancel</button>
									</div>
								</form>
							{:else}
								<!-- Display Mode -->
								<div class="player-info">
									<div class="avatar">
										<span>♟</span>
									</div>
									<div class="details">
										<h3 class="player-name">{player.name}</h3>
										<div class="rating-display">
											<span class="rating-label">ELO</span>
											<span class="rating-val">{player.rating}</span>
										</div>
									</div>
								</div>
								<div class="actions">
									<button class="btn btn-secondary btn-sm" onclick={() => startEdit(player)}>
										Edit
									</button>
									<form method="POST" action="?/delete" use:enhance class="delete-form">
										<input type="hidden" name="id" value={player.id} />
										<button type="submit" class="btn btn-danger btn-sm" onclick={(e) => {
											if (!confirm(`Are you sure you want to delete ${player.name}?`)) {
												e.preventDefault();
											}
										}}>
											Delete
										</button>
									</form>
								</div>
							{/if}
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

	/* Form Card Specifics */
	.form-card {
		position: sticky;
		top: 100px;
	}

	.player-form {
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

	/* Cards Grid */
	.cards-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}

	@media (max-width: 600px) {
		.cards-grid {
			grid-template-columns: 1fr;
		}
	}

	.player-card {
		display: flex;
		flex-direction: column;
		justify-content: space-between;
		gap: 1.5rem;
		padding: 1.25rem;
		transition: all 0.2s ease;
	}

	.player-card.editing {
		border-color: var(--border-focus);
	}

	.player-info {
		display: flex;
		align-items: center;
		gap: 1rem;
	}

	.avatar {
		width: 3.5rem;
		height: 3.5rem;
		border-radius: 50%;
		background: rgba(255, 255, 255, 0.03);
		border: 1px solid var(--border-color);
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 1.75rem;
		color: var(--primary);
	}

	.details {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.player-name {
		font-size: 1.1rem;
		font-weight: 600;
		color: var(--text-primary);
		line-height: 1.2;
	}

	.rating-display {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.rating-label {
		font-size: 0.7rem;
		font-weight: 700;
		color: var(--text-muted);
		background-color: var(--bg-tertiary);
		padding: 0.1rem 0.3rem;
		border-radius: 4px;
	}

	.rating-val {
		font-size: 0.95rem;
		font-weight: 700;
		color: var(--primary);
	}

	.actions {
		display: flex;
		justify-content: flex-end;
		gap: 0.5rem;
		border-top: 1px solid var(--border-color);
		padding-top: 0.75rem;
	}

	/* Inline Form Styling */
	.edit-form {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		width: 100%;
	}

	.edit-form .form-group {
		margin-bottom: 0;
	}

	.button-row {
		display: flex;
		gap: 0.5rem;
		justify-content: flex-end;
		margin-top: 0.5rem;
	}
</style>
