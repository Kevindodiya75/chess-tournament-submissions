<script>
	import { invalidateAll } from '$app/navigation';

	let { data } = $props();

	let newName = $state('');
	let newEmail = $state('');
	let newRating = $state(1200);
	let formError = $state('');
	let submitting = $state(false);

	let editingId = $state(null);
	let editName = $state('');
	let editEmail = $state('');
	let editRating = $state(1200);

	async function createPlayer(event) {
		event.preventDefault();
		formError = '';
		if (!newName.trim()) {
			formError = 'Name is required.';
			return;
		}
		submitting = true;
		try {
			const res = await fetch('/api/players', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ name: newName, email: newEmail, rating: Number(newRating) })
			});
			if (!res.ok) {
				const body = await res.json();
				formError = body.error ?? 'Failed to create player.';
				return;
			}
			newName = '';
			newEmail = '';
			newRating = 1200;
			await invalidateAll();
		} finally {
			submitting = false;
		}
	}

	function startEdit(player) {
		editingId = player.id;
		editName = player.name;
		editEmail = player.email ?? '';
		editRating = player.rating;
	}

	function cancelEdit() {
		editingId = null;
	}

	async function saveEdit(id) {
		const res = await fetch(`/api/players/${id}`, {
			method: 'PUT',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ name: editName, email: editEmail, rating: Number(editRating) })
		});
		if (res.ok) {
			editingId = null;
			await invalidateAll();
		}
	}

	async function removePlayer(id) {
		if (!confirm('Delete this player? This also removes them from any tournaments.')) return;
		const res = await fetch(`/api/players/${id}`, { method: 'DELETE' });
		if (res.ok) await invalidateAll();
	}
</script>

<h1>Players</h1>

<div class="card">
	<h2>Add a player</h2>
	<form class="inline" onsubmit={createPlayer}>
		<div class="field">
			<label for="name">Name</label>
			<input id="name" bind:value={newName} placeholder="Magnus Carlsen" />
		</div>
		<div class="field">
			<label for="email">Email (optional)</label>
			<input id="email" type="email" bind:value={newEmail} placeholder="player@example.com" />
		</div>
		<div class="field">
			<label for="rating">Rating</label>
			<input id="rating" type="number" bind:value={newRating} style="width: 6rem" />
		</div>
		<button type="submit" disabled={submitting}>Add player</button>
	</form>
	{#if formError}<p class="error">{formError}</p>{/if}
</div>

<div class="card">
	<h2>All players ({data.players.length})</h2>
	{#if data.players.length === 0}
		<p class="muted">No players yet. Add one above.</p>
	{:else}
		<table>
			<thead>
				<tr>
					<th>Name</th>
					<th>Email</th>
					<th>Rating</th>
					<th></th>
				</tr>
			</thead>
			<tbody>
				{#each data.players as player (player.id)}
					<tr>
						{#if editingId === player.id}
							<td><input bind:value={editName} /></td>
							<td><input bind:value={editEmail} /></td>
							<td><input type="number" bind:value={editRating} style="width: 5rem" /></td>
							<td class="row-actions">
								<button onclick={() => saveEdit(player.id)}>Save</button>
								<button class="secondary" onclick={cancelEdit}>Cancel</button>
							</td>
						{:else}
							<td>{player.name}</td>
							<td class="muted">{player.email ?? '—'}</td>
							<td>{player.rating}</td>
							<td class="row-actions">
								<button class="secondary" onclick={() => startEdit(player)}>Edit</button>
								<button class="danger" onclick={() => removePlayer(player.id)}>Delete</button>
							</td>
						{/if}
					</tr>
				{/each}
			</tbody>
		</table>
	{/if}
</div>
