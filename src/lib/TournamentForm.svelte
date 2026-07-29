<script>
	const { tournament = { id: '', name: '', date: '', location: '', registeredPlayers: [] }, onSave, onCancel } = $props();
	let formState = $state({ ...tournament });

	$effect(() => {
		if (tournament.id !== formState.id) {
			formState = { ...tournament };
		}
	});

	function handleSubmit(event) {
		event.preventDefault();
		if (!formState.name.trim()) return;
		onSave({ ...formState, registeredPlayers: formState.registeredPlayers ?? [] });
	}
</script>

<form class="tournament-form" onsubmit={handleSubmit}>
	<div class="field-grid">
		<label>
			<span>Name</span>
			<input type="text" bind:value={formState.name} placeholder="Tournament name" required />
		</label>

		<label>
			<span>Date</span>
			<input type="date" bind:value={formState.date} required />
		</label>

		<label>
			<span>Location</span>
			<input type="text" bind:value={formState.location} placeholder="Location" required />
		</label>
	</div>

	<div class="form-actions">
		<button type="button" class="cancel" onclick={onCancel}>Cancel</button>
		<button type="submit">Save tournament</button>
	</div>
</form>

<style>
	.tournament-form {
		display: grid;
		gap: 1rem;
		padding: 1.5rem;
		border-radius: 1rem;
		background: #ffffff;
		box-shadow: 0 6px 18px rgba(15, 23, 42, 0.05);
	}

	.field-grid {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
		gap: 1rem;
	}

	label {
		display: grid;
		gap: 0.5rem;
		font-size: 0.95rem;
	}

	input {
		width: 100%;
		padding: 0.9rem 1rem;
		border: 1px solid #d1d5db;
		border-radius: 0.85rem;
		background: #f9fafb;
		font-size: 0.95rem;
		color: #111827;
	}

	input:focus {
		outline: none;
		border-color: #2563eb;
		box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.12);
	}

	.form-actions {
		display: flex;
		justify-content: flex-end;
		gap: 0.75rem;
	}

	button {
		padding: 0.85rem 1.25rem;
		border: none;
		border-radius: 999px;
		font-weight: 700;
		cursor: pointer;
	}

	button.cancel {
		background: #f3f4f6;
		color: #374151;
	}

	button:not(.cancel) {
		background: #2563eb;
		color: #ffffff;
	}

	@media (max-width: 840px) {
		.field-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
