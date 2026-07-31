<script>
	import {
		tournaments,
		addTournament,
		updateTournament,
		removeTournament,
		registerPlayer,
		unregisterPlayer
	} from '$lib/stores/tournaments.js';
	import { players } from '$lib/stores/players.js';
	import { clearMatchesForTournament } from '$lib/stores/matches.js';
	import TournamentForm from '$lib/components/TournamentForm.svelte';
	import TournamentTable from '$lib/components/TournamentTable.svelte';
	import Modal from '$lib/components/Modal.svelte';

	let formModalOpen = false;
	let deleteModalOpen = false;
	let rosterModalOpen = false;
	let editingTournament = null;
	let tournamentPendingDelete = null;
	let managingTournament = null;

	let rosterSearch = '';

	function openAddModal() {
		editingTournament = null;
		formModalOpen = true;
	}

	function openEditModal(event) {
		editingTournament = event.detail;
		formModalOpen = true;
	}

	function handleSubmit(event) {
		if (editingTournament) {
			updateTournament(editingTournament.id, event.detail);
		} else {
			addTournament(event.detail);
		}
		formModalOpen = false;
	}

	function openDeleteModal(event) {
		tournamentPendingDelete = event.detail;
		deleteModalOpen = true;
	}

	function confirmDelete() {
		clearMatchesForTournament(tournamentPendingDelete.id);
		removeTournament(tournamentPendingDelete.id);
		deleteModalOpen = false;
		tournamentPendingDelete = null;
	}

	function openRosterModal(event) {
		managingTournament = event.detail;
		rosterSearch = '';
		rosterModalOpen = true;
	}

	// Keep the modal in sync with the live store as registrations change.
	$: liveTournament = managingTournament ? $tournaments.find((t) => t.id === managingTournament.id) : null;

	$: rosterCandidates = $players.filter((p) => p.name.toLowerCase().includes(rosterSearch.toLowerCase()));

	function toggleRegistration(playerId) {
		if (!liveTournament) return;
		if (liveTournament.playerIds.includes(playerId)) {
			unregisterPlayer(liveTournament.id, playerId);
		} else {
			registerPlayer(liveTournament.id, playerId);
		}
	}
</script>

<svelte:head>
	<title>Tournaments · Rook &amp; Ranks</title>
</svelte:head>

<div class="space-y-6">
	<div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
		<div>
			<h1 class="font-display text-2xl font-semibold text-ink-900 sm:text-3xl">Tournaments</h1>
			<p class="mt-1 text-sm text-ink-700/60">Create tournaments and register players into each one.</p>
		</div>
		<button class="btn-primary" on:click={openAddModal}>+ Create tournament</button>
	</div>

	<TournamentTable tournaments={$tournaments} on:edit={openEditModal} on:delete={openDeleteModal} on:manage={openRosterModal} />
</div>

<Modal
	open={formModalOpen}
	title={editingTournament ? 'Edit tournament' : 'Create tournament'}
	on:close={() => (formModalOpen = false)}
>
	<TournamentForm tournament={editingTournament} on:submit={handleSubmit} on:cancel={() => (formModalOpen = false)} />
</Modal>

<Modal open={deleteModalOpen} title="Delete tournament" on:close={() => (deleteModalOpen = false)}>
	<p class="text-sm text-ink-700">
		Are you sure you want to delete <span class="font-semibold text-ink-900">{tournamentPendingDelete?.name}</span>?
		This will also remove its match history.
	</p>
	<div class="mt-6 flex justify-end gap-3">
		<button class="btn-secondary" on:click={() => (deleteModalOpen = false)}>Cancel</button>
		<button class="btn-danger" on:click={confirmDelete}>Delete tournament</button>
	</div>
</Modal>

<Modal open={rosterModalOpen} title={`Manage players · ${liveTournament?.name ?? ''}`} on:close={() => (rosterModalOpen = false)}>
	<div class="space-y-3">
		<input class="input" placeholder="Search players..." bind:value={rosterSearch} />
		<div class="max-h-72 space-y-1 overflow-y-auto pr-1">
			{#each rosterCandidates as candidate (candidate.id)}
				<label class="flex items-center justify-between rounded-lg px-3 py-2 hover:bg-ivory-100">
					<span class="text-sm text-ink-900">
						{candidate.name} <span class="text-ink-700/50">· {candidate.country}</span>
					</span>
					<input
						type="checkbox"
						class="h-4 w-4 rounded border-ink-900/20 text-felt-600 focus:ring-felt-500/30"
						checked={liveTournament?.playerIds.includes(candidate.id)}
						on:change={() => toggleRegistration(candidate.id)}
					/>
				</label>
			{:else}
				<p class="px-3 py-6 text-center text-sm text-ink-700/50">No players match your search.</p>
			{/each}
		</div>
		<p class="text-xs text-ink-700/50">{liveTournament?.playerIds.length ?? 0} player(s) registered</p>
	</div>
</Modal>
