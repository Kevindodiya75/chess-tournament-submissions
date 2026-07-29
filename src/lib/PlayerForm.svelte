<script>
	const { player = { id: '', name: '', age: '', rating: '', country: '' }, onSave, onCancel } = $props();
	let formState = $state({ ...player });

	$effect(() => {
		if (player.id !== formState.id) {
			formState = { ...player };
		}
	});

	function handleSubmit(event) {
		event.preventDefault();
		if (!formState.name.trim()) return;
		onSave(formState);
	}
</script>

<form class="player-form" onsubmit={handleSubmit}>
	<div class="field-grid">
		<label>
			<span>Name</span>
			<input type="text" bind:value={formState.name} placeholder="Enter player name" required />
		</label>

		<label>
			<span>Age</span>
			<input type="number" min="6" max="100" bind:value={formState.age} placeholder="Age" required />
		</label>

		<label>
			<span>Rating</span>
			<input type="number" min="0" bind:value={formState.rating} placeholder="Rating" required />
		</label>

		<label>
			<span>Country</span>
			<input type="text" bind:value={formState.country} placeholder="Country" required />
		</label>
	</div>

	<div class="form-actions">
		<button type="button" class="cancel" onclick={onCancel}>Cancel</button>
		<button type="submit">Save player</button>
	</div>
</form>

<style>
	.player-form {
		display: grid;
		gap: 1rem;
		padding: 1.5rem;
		border-radius: 1rem;
		background: #ffffff;
		box-shadow: 0 6px 18px rgba(15, 23, 42, 0.05);
	}

	.field-grid {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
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

	@media (max-width: 640px) {
		.field-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
