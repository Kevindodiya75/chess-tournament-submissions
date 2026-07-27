<script>
	let { tournaments, players, editTournament, deleteTournament } = $props();

	function getPlayerName(playerId) {
		const player = players.find((item) => item.id === playerId);

		return player ? player.name : 'Player unavailable';
	}

	function formatDate(dateValue) {
		if (!dateValue) {
			return '';
		}

		const [year, month, day] = dateValue.split('-');

		return `${day}/${month}/${year}`;
	}
</script>

<div class="table-container">
	{#if tournaments.length === 0}
		<div class="empty-state">
			<h3>No tournaments created</h3>
			<p>Create your first tournament using the form above.</p>
		</div>
	{:else}
		<table>
			<thead>
				<tr>
					<th>No.</th>
					<th>Tournament</th>
					<th>Date</th>
					<th>Players</th>
					<th>Status</th>
					<th>Actions</th>
				</tr>
			</thead>

			<tbody>
				{#each tournaments as tournament, index (tournament.id)}
					<tr>
						<td>{index + 1}</td>

						<td class="tournament-name">
							{tournament.name}
						</td>

						<td>{formatDate(tournament.date)}</td>

						<td>
							<div class="player-tags">
								{#each tournament.playerIds as playerId}
									<span class="player-tag">
										{getPlayerName(playerId)}
									</span>
								{/each}
							</div>
						</td>

						<td>
							<span class="status-badge">
								{tournament.status}
							</span>
						</td>

						<td>
							<div class="table-actions">
								<button
									class="edit-button"
									type="button"
									onclick={() => editTournament(tournament)}
								>
									Edit
								</button>

								<button
									class="delete-button"
									type="button"
									onclick={() => deleteTournament(tournament.id)}
								>
									Delete
								</button>
							</div>
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
	{/if}
</div>