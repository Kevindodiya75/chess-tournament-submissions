<script>
	let { players, editPlayer, deletePlayer } = $props();
</script>

<div class="table-container">
	{#if players.length === 0}
		<div class="empty-state">
			<h3>No players added</h3>
			<p>Add your first chess player using the form above.</p>
		</div>
	{:else}
		<table>
			<thead>
				<tr>
					<th>No.</th>
					<th>Name</th>
					<th>Email</th>
					<th>Rating</th>
					<th>Actions</th>
				</tr>
			</thead>

			<tbody>
				{#each players as player, index (player.id)}
					<tr>
						<td>{index + 1}</td>
						<td class="player-name">{player.name}</td>
						<td>{player.email}</td>
						<td>{player.rating}</td>
						<td>
							<div class="table-actions">
								<button
									class="edit-button"
									type="button"
									onclick={() => editPlayer(player)}
								>
									Edit
								</button>

								<button
									class="delete-button"
									type="button"
									onclick={() => deletePlayer(player.id)}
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