<script>
	import { players, addPlayer, updatePlayer, removePlayer } from '$lib/stores/players.js';
	import PlayerForm from '$lib/components/PlayerForm.svelte';
	import PlayerTable from '$lib/components/PlayerTable.svelte';
	import Modal from '$lib/components/Modal.svelte';

	let formModalOpen = false;
	let deleteModalOpen = false;
	let editingPlayer = null;
	let playerPendingDelete = null;

	function openAddModal() {
		editingPlayer = null;
		formModalOpen = true;
	}

	function openEditModal(event) {
		editingPlayer = event.detail;
		formModalOpen = true;
	}

	function handleSubmit(event) {
		if (editingPlayer) {
			updatePlayer(editingPlayer.id, event.detail);
		} else {
			addPlayer(event.detail);
		}
		formModalOpen = false;
	}

	function openDeleteModal(event) {
		playerPendingDelete = event.detail;
		deleteModalOpen = true;
	}

	function confirmDelete() {
		removePlayer(playerPendingDelete.id);
		deleteModalOpen = false;
		playerPendingDelete = null;
	}
</script>

<svelte:head>
	<title>Players · Rook &amp; Ranks</title>
</svelte:head>

<div class="space-y-6">
	<div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
		<div>
			<h1 class="font-display text-2xl font-semibold text-ink-900 sm:text-3xl">Players</h1>
			<p class="mt-1 text-sm text-ink-700/60">Manage the roster of players eligible for tournaments.</p>
		</div>
		<button class="btn-primary" on:click={openAddModal}>+ Add player</button>
	</div>

	<PlayerTable players={$players} on:edit={openEditModal} on:delete={openDeleteModal} />
</div>

<Modal open={formModalOpen} title={editingPlayer ? 'Edit player' : 'Add player'} on:close={() => (formModalOpen = false)}>
	<PlayerForm player={editingPlayer} on:submit={handleSubmit} on:cancel={() => (formModalOpen = false)} />
</Modal>

<Modal open={deleteModalOpen} title="Delete player" on:close={() => (deleteModalOpen = false)}>
	<p class="text-sm text-ink-700">
		Are you sure you want to delete <span class="font-semibold text-ink-900">{playerPendingDelete?.name}</span>?
		This cannot be undone and will not remove them from past match history.
	</p>
	<div class="mt-6 flex justify-end gap-3">
		<button class="btn-secondary" on:click={() => (deleteModalOpen = false)}>Cancel</button>
		<button class="btn-danger" on:click={confirmDelete}>Delete player</button>
	</div>
</Modal>
