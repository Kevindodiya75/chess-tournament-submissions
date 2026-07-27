<script>
	let { players, tournamentName = $bindable(''), tournamentDate = $bindable(''), selectedPlayerIds = $bindable([]), editingId, saveTournament, cancelTournamentEdit } = $props();
</script>

<form class="tournament-form" onsubmit={saveTournament}>
	<div class="tournament-fields">
		<div class="form-group">
			<label for="tournament-name">Tournament Name</label>
			<input
				id="tournament-name"
				type="text"
				placeholder="Enter tournament name"
				bind:value={tournamentName}
				required
			/>
		</div>

		<div class="form-group">
			<label for="tournament-date">Tournament Date</label>
			<input
				id="tournament-date"
				type="date"
				bind:value={tournamentDate}
				required
			/>
		</div>
	</div>

	<div class="player-selection">
		<div class="selection-heading">
			<div>
				<h3>Select Players</h3>
				<p>Select exactly four players for the tournament.</p>
			</div>

			<span class="selection-count">
				{selectedPlayerIds.length}/4 selected
			</span>
		</div>

		{#if players.length === 0}
			<p class="selection-warning">
				Add players before creating a tournament.
			</p>
		{:else}
			<div class="player-selection-grid">
				{#each players as player (player.id)}
					<label class="player-option">
						<input
							type="checkbox"
							value={player.id}
							bind:group={selectedPlayerIds}
							disabled={selectedPlayerIds.length === 4 &&
								!selectedPlayerIds.includes(player.id)}
						/>

						<span>
							<strong>{player.name}</strong>
							<small>Rating: {player.rating}</small>
						</span>
					</label>
				{/each}
			</div>
		{/if}
	</div>

	<div class="form-actions tournament-actions">
		<button
			class="primary-button"
			type="submit"
			disabled={players.length < 4}
		>
			{editingId === null ? 'Create Tournament' : 'Update Tournament'}
		</button>

		{#if editingId !== null}
			<button
				class="secondary-button"
				type="button"
				onclick={cancelTournamentEdit}
			>
				Cancel
			</button>
		{/if}
	</div>
</form>