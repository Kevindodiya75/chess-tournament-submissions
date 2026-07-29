<script>
	const { matches = [], players = [], onDelete } = $props();

	function playerName(id) {
		const player = players.find((item) => item.id === id);
		return player ? player.name : 'Unknown';
	}
</script>

<div class="table-shell">
	{#if matches.length > 0}
		<div class="table-header">
			<div>Match</div>
			<div>Tournament</div>
			<div>Winner</div>
			<div>Loser</div>
			<div>Actions</div>
		</div>

		{#each matches as match}
			<div class="table-row">
				<div>{playerName(match.playerA)} vs {playerName(match.playerB)}</div>
				<div>{match.tournamentName}</div>
				<div>{playerName(match.winner)}</div>
				<div>{playerName(match.loser)}</div>
				<div class="row-actions">
					<button class="danger" onclick={() => onDelete(match.id)}>Delete</button>
				</div>
			</div>
		{/each}
	{:else}
		<div class="empty-row">No match history yet.</div>
	{/if}
</div>

<style>
	.table-shell {
		border-radius: 1rem;
		background: #ffffff;
		overflow: hidden;
		box-shadow: 0 6px 18px rgba(15, 23, 42, 0.05);
	}

	.table-header,
	.table-row {
		display: grid;
		grid-template-columns: 2fr 1.2fr 1fr 1fr 1fr;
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

	.row-actions {
		display: flex;
		justify-content: flex-end;
	}

	button {
		padding: 0.55rem 0.9rem;
		border: none;
		border-radius: 999px;
		font-size: 0.9rem;
		font-weight: 700;
		cursor: pointer;
		background: #ef4444;
		color: #ffffff;
	}

	.empty-row {
		padding: 2rem;
		text-align: center;
		color: #6b7280;
	}

	@media (max-width: 840px) {
		.table-header,
		.table-row {
			grid-template-columns: 1.5fr 1fr 1fr 1fr;
		}
		.table-row div:nth-child(4) {
			display: none;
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
