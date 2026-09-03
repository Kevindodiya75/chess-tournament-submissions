<script>
	import { invalidateAll } from '$app/navigation';

	let { data } = $props();

	let newName = $state('');
	let newDescription = $state('');
	let formError = $state('');
	let submitting = $state(false);

	async function createTournament(event) {
		event.preventDefault();
		formError = '';
		if (!newName.trim()) {
			formError = 'Name is required.';
			return;
		}
		submitting = true;
		try {
			const res = await fetch('/api/tournaments', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ name: newName, description: newDescription })
			});
			if (!res.ok) {
				const body = await res.json();
				formError = body.error ?? 'Failed to create tournament.';
				return;
			}
			newName = '';
			newDescription = '';
			await invalidateAll();
		} finally {
			submitting = false;
		}
	}

	async function removeTournament(id) {
		if (!confirm('Delete this tournament and all its matches?')) return;
		const res = await fetch(`/api/tournaments/${id}`, { method: 'DELETE' });
		if (res.ok) await invalidateAll();
	}
</script>

<h1>Tournaments</h1>

<div class="card">
	<h2>Create a tournament</h2>
	<form class="inline" onsubmit={createTournament}>
		<div class="field">
			<label for="tname">Name</label>
			<input id="tname" bind:value={newName} placeholder="Spring Open 2026" />
		</div>
		<div class="field">
			<label for="tdesc">Description (optional)</label>
			<input id="tdesc" bind:value={newDescription} placeholder="Weekly club tournament" />
		</div>
		<button type="submit" disabled={submitting}>Create tournament</button>
	</form>
	{#if formError}<p class="error">{formError}</p>{/if}
</div>

<div class="card">
	<h2>All tournaments ({data.tournaments.length})</h2>
	{#if data.tournaments.length === 0}
		<p class="muted">No tournaments yet. Create one above.</p>
	{:else}
		<table>
			<thead>
				<tr>
					<th>Name</th>
					<th>Status</th>
					<th>Players</th>
					<th></th>
				</tr>
			</thead>
			<tbody>
				{#each data.tournaments as t (t.id)}
					<tr>
						<td><a href={`/tournaments/${t.id}`}>{t.name}</a></td>
						<td><span class={`badge status-${t.status}`}>{t.status}</span></td>
						<td>{t.player_count}</td>
						<td class="row-actions">
							<a href={`/tournaments/${t.id}`}><button class="secondary">Open</button></a>
							<button class="danger" onclick={() => removeTournament(t.id)}>Delete</button>
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
	{/if}
</div>
