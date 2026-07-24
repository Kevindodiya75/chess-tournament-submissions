<script>
	import { tournaments } from '$lib/stores/tournaments.js';
	import { matches } from '$lib/stores/matches.js';
	import Modal from '$lib/components/common/Modal.svelte';
	import Button from '$lib/components/common/Button.svelte';
	import Badge from '$lib/components/common/Badge.svelte';
	import EmptyState from '$lib/components/common/EmptyState.svelte';

	let showModal = $state(false);
	let tname = $state('');
	let err = $state('');

	function create() {
		if (!tname.trim()) { err = 'Name is required'; return; }
		tournaments.add(tname);
		tname = '';
		showModal = false;
	}

	function del(t) {
		if (!confirm(`Delete "${t.name}"? This removes all its matches too.`)) return;
		matches.clearTournament(t.id);
		tournaments.remove(t.id);
	}

	const fmt = (iso) => new Date(iso).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
</script>

<svelte:head><title>Tournaments</title></svelte:head>

<div class="hdr">
	<div>
		<h1>Tournaments</h1>
		<p>Create and manage chess tournaments.</p>
	</div>
	<Button onclick={() => { tname = ''; err = ''; showModal = true; }}>+ New Tournament</Button>
</div>

{#if $tournaments.length === 0}
	<EmptyState icon="🏆" message="No tournaments yet." />
{:else}
	<div class="grid">
		{#each $tournaments as t (t.id)}
			<div class="card">
				<div class="card-top">
					<span class="tname">{t.name}</span>
					<Badge status={t.status} />
				</div>
				<div class="meta">
					<span>👥 {t.playerIds.length} players</span>
					<span>📅 {fmt(t.createdAt)}</span>
				</div>
				<div class="card-footer">
					<a href="/tournaments/{t.id}" class="view-btn">Open →</a>
					<Button variant="danger" onclick={() => del(t)}>Delete</Button>
				</div>
			</div>
		{/each}
	</div>
{/if}

<Modal open={showModal} title="New Tournament" onclose={() => showModal = false}>
	<form onsubmit={(e) => { e.preventDefault(); create(); }}>
		<label>
			Name
			<input type="text" bind:value={tname} placeholder="e.g. Spring Open 2025" />
		</label>
		{#if err}<p class="err">{err}</p>{/if}
		<div class="row">
			<Button variant="ghost" type="button" onclick={() => showModal = false}>Cancel</Button>
			<Button type="submit">Create</Button>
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

	.grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(270px, 1fr));
		gap: 14px;
	}

	.card {
		background: #fff;
		border: 1px solid #e5e7eb;
		border-radius: 10px;
		padding: 18px;
		display: flex;
		flex-direction: column;
		gap: 12px;
		transition: box-shadow 0.15s;
	}

	.card:hover { box-shadow: 0 4px 14px rgba(0,0,0,0.07); }

	.card-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 8px;
	}

	.tname { font-weight: 600; font-size: 1rem; }

	.meta { display: flex; gap: 14px; font-size: 0.83rem; color: #6b7280; }

	.card-footer {
		display: flex;
		gap: 8px;
		align-items: center;
	}

	.view-btn {
		flex: 1;
		background: #2563eb;
		color: #fff;
		text-decoration: none;
		text-align: center;
		padding: 8px;
		border-radius: 6px;
		font-size: 0.88rem;
		font-weight: 500;
	}

	.view-btn:hover { opacity: 0.85; }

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

	.err { margin: 0; font-size: 0.83rem; color: #dc2626; }
	.row { display: flex; justify-content: flex-end; gap: 8px; }
</style>
