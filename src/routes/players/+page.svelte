<script>
	import { players } from '$lib/stores/players.js';
	import Modal from '$lib/components/common/Modal.svelte';
	import Button from '$lib/components/common/Button.svelte';
	import EmptyState from '$lib/components/common/EmptyState.svelte';

	let showModal = $state(false);
	let editing = $state(null);
	let name = $state('');
	let rating = $state(1200);
	let err = $state('');

	function openAdd() {
		editing = null;
		name = '';
		rating = 1200;
		err = '';
		showModal = true;
	}

	function openEdit(p) {
		editing = p;
		name = p.name;
		rating = p.rating;
		err = '';
		showModal = true;
	}

	function submit() {
		if (!name.trim()) { err = 'Name is required'; return; }
		if (rating < 0 || rating > 3000) { err = 'Rating must be 0–3000'; return; }

		if (editing) {
			players.edit(editing.id, { name: name.trim(), rating: +rating });
		} else {
			players.add(name, rating);
		}

		showModal = false;
	}

	function del(p) {
		if (confirm(`Remove ${p.name}?`)) players.remove(p.id);
	}

	const fmt = (iso) => new Date(iso).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
</script>

<svelte:head><title>Players</title></svelte:head>

<div class="hdr">
	<div>
		<h1>Players</h1>
		<p>Manage your player pool.</p>
	</div>
	<Button onclick={openAdd}>+ Add Player</Button>
</div>

{#if $players.length === 0}
	<EmptyState icon="♟" message="No players yet. Add one to get started." />
{:else}
	<div class="table-wrap">
		<table>
			<thead>
				<tr>
					<th>#</th>
					<th>Name</th>
					<th>Rating</th>
					<th>Added</th>
					<th></th>
				</tr>
			</thead>
			<tbody>
				{#each $players as p, i (p.id)}
					<tr>
						<td class="muted">{i + 1}</td>
						<td><strong>{p.name}</strong></td>
						<td class="blue">{p.rating}</td>
						<td class="muted">{fmt(p.createdAt)}</td>
						<td class="acts">
							<Button variant="ghost" onclick={() => openEdit(p)}>Edit</Button>
							<Button variant="danger" onclick={() => del(p)}>Delete</Button>
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
	</div>
{/if}

<Modal open={showModal} title={editing ? 'Edit Player' : 'Add Player'} onclose={() => showModal = false}>
	<form onsubmit={(e) => { e.preventDefault(); submit(); }}>
		<label>
			Name
			<input type="text" bind:value={name} placeholder="e.g. Magnus Carlsen" />
		</label>
		<label>
			Rating
			<input type="number" bind:value={rating} min="0" max="3000" />
		</label>
		{#if err}<p class="err">{err}</p>{/if}
		<div class="row">
			<Button variant="ghost" type="button" onclick={() => showModal = false}>Cancel</Button>
			<Button type="submit">{editing ? 'Save' : 'Add'}</Button>
		</div>
	</form>
</Modal>

<style>
	.hdr {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 24px;
		gap: 12px;
		flex-wrap: wrap;
	}

	.hdr h1 { font-size: 1.5rem; margin-bottom: 2px; }
	.hdr p  { margin: 0; color: #6b7280; font-size: 0.88rem; }

	.table-wrap {
		background: #fff;
		border: 1px solid #e5e7eb;
		border-radius: 10px;
		overflow: hidden;
	}

	table { width: 100%; border-collapse: collapse; }

	th, td { padding: 11px 14px; text-align: left; }

	th {
		font-size: 0.78rem;
		font-weight: 600;
		text-transform: uppercase;
		letter-spacing: 0.04em;
		color: #6b7280;
		background: #f9fafb;
		border-bottom: 1px solid #e5e7eb;
	}

	tbody tr { border-bottom: 1px solid #f3f4f6; }
	tbody tr:last-child { border-bottom: none; }
	tbody tr:hover { background: #f9fafb; }

	.muted { color: #9ca3af; font-size: 0.85rem; }
	.blue  { color: #2563eb; font-weight: 600; }

	.acts { display: flex; gap: 6px; }

	/* form */
	form { display: flex; flex-direction: column; gap: 14px; }

	label {
		display: flex;
		flex-direction: column;
		gap: 5px;
		font-size: 0.875rem;
		font-weight: 500;
	}

	input {
		padding: 8px 11px;
		border: 1px solid #d1d5db;
		border-radius: 6px;
		font-size: 0.9rem;
		outline: none;
	}

	input:focus { border-color: #2563eb; box-shadow: 0 0 0 3px rgba(37,99,235,0.1); }

	.err  { margin: 0; font-size: 0.83rem; color: #dc2626; }
	.row  { display: flex; justify-content: flex-end; gap: 8px; }
</style>
