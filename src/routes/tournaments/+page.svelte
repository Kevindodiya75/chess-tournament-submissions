<script lang="ts">
	import { enhance } from '$app/forms';
	import { flip } from 'svelte/animate';
	import TournamentForm from '$lib/components/TournamentForm.svelte';
	import ConfirmDialog from '$lib/components/ConfirmDialog.svelte';
	import Modal from '$lib/components/Modal.svelte';
	import Pagination from '$lib/components/Pagination.svelte';
	import Spinner from '$lib/components/Spinner.svelte';
	import StatusBadge from '$lib/components/StatusBadge.svelte';
	import { getFailureMessage } from '$lib/utils/form';
	import { toast } from '$lib/stores/toast';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();

	const PAGE_SIZE = 10;
	const uid = $props.id();
	const createModalTitleId = `new-tournament-title-${uid}`;

	let searchQuery = $state('');
	let currentPage = $state(1);
	let showCreateModal = $state(false);
	let tournamentPendingDeleteId = $state<string | null>(null);
	let isCreating = $state(false);
	let isDeleting = $state(false);

	$effect(() => {
		searchQuery;
		currentPage = 1;
	});

	const filteredTournaments = $derived(
		data.tournaments.filter((t) => {
			const query = searchQuery.trim().toLowerCase();
			return !query || t.name.toLowerCase().includes(query);
		})
	);

	const totalPages = $derived(Math.max(1, Math.ceil(filteredTournaments.length / PAGE_SIZE)));

	const visibleTournaments = $derived(
		filteredTournaments.slice((currentPage - 1) * PAGE_SIZE, currentPage * PAGE_SIZE)
	);

	const tournamentPendingDelete = $derived(
		data.tournaments.find((t) => t.id === tournamentPendingDeleteId) ?? null
	);

	let deleteFormEl: HTMLFormElement;
</script>

<div class="mx-auto max-w-4xl px-6 py-10">
	<div class="flex items-center justify-between">
		<div>
			<h1 class="text-2xl font-semibold text-slate-900">Tournaments</h1>
			<p class="mt-1 text-sm text-slate-500">{data.tournaments.length} total</p>
		</div>
		<button
			onclick={() => (showCreateModal = true)}
			class="rounded-lg bg-slate-900 px-4 py-2 text-sm font-medium text-white hover:bg-slate-800"
		>
			New Tournament
		</button>
	</div>

	<div class="mt-6">
		<label for="tournament-search" class="sr-only">Search tournaments by name</label>
		<input
			id="tournament-search"
			type="search"
			bind:value={searchQuery}
			placeholder="Search tournaments…"
			class="w-full max-w-xs rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-slate-500 focus:ring-1 focus:ring-slate-500 focus:outline-none"
		/>
	</div>

	<div class="mt-4 overflow-hidden rounded-xl bg-white shadow-sm">
		{#if visibleTournaments.length === 0}
			<div class="p-10 text-center text-sm text-slate-400">
				{data.tournaments.length === 0
					? 'No tournaments yet — create your first one to get started.'
					: 'No tournaments match your search.'}
			</div>
		{:else}
			<div class="overflow-x-auto">
				<table class="w-full text-left text-sm">
					<thead class="border-b border-slate-100 text-xs text-slate-400 uppercase">
						<tr>
							<th class="px-5 py-3 font-medium">Name</th>
							<th class="px-5 py-3 font-medium">Status</th>
							<th class="px-5 py-3 font-medium">Players</th>
							<th class="px-5 py-3 font-medium">Rounds</th>
							<th class="px-5 py-3"><span class="sr-only">Actions</span></th>
						</tr>
					</thead>
					<tbody class="divide-y divide-slate-100">
						{#each visibleTournaments as tournament (tournament.id)}
							<tr animate:flip={{ duration: 200 }}>
								<td class="px-5 py-3 font-medium whitespace-nowrap text-slate-900">
									<a href="/tournaments/{tournament.id}" class="hover:underline">{tournament.name}</a>
								</td>
								<td class="px-5 py-3 whitespace-nowrap">
									<StatusBadge status={tournament.status} />
								</td>
								<td class="px-5 py-3 whitespace-nowrap text-slate-500">{tournament._count.participants}</td>
								<td class="px-5 py-3 whitespace-nowrap text-slate-500">
									{tournament.currentRound} / {tournament.totalRounds}
								</td>
								<td class="px-5 py-3 text-right whitespace-nowrap">
									<a
										href="/tournaments/{tournament.id}/edit"
										class="text-slate-500 hover:text-slate-900"
									>
										Edit
									</a>
									<button
										onclick={() => (tournamentPendingDeleteId = tournament.id)}
										class="ml-3 text-red-500 hover:text-red-700"
									>
										Delete
									</button>
								</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
		{/if}
	</div>

	<div class="mt-4">
		<Pagination {currentPage} {totalPages} onPageChange={(page) => (currentPage = page)} />
	</div>
</div>

<Modal open={showCreateModal} titleId={createModalTitleId} onClose={() => (showCreateModal = false)}>
	<h2 id={createModalTitleId} class="text-base font-semibold text-slate-900">New Tournament</h2>

	<form
		method="POST"
		action="?/create"
		use:enhance={() => {
			isCreating = true;
			return async ({ result, update }) => {
				isCreating = false;
				if (result.type === 'success') {
					toast.success('Tournament created');
					showCreateModal = false;
				} else if (result.type === 'failure') {
					toast.error('Check the highlighted fields');
				}
				await update();
			};
		}}
		class="mt-4"
	>
		<TournamentForm values={form?.values} errors={form?.errors} />

		<div class="mt-6 flex justify-end gap-2">
			<button
				type="button"
				onclick={() => (showCreateModal = false)}
				disabled={isCreating}
				class="rounded-lg px-3 py-2 text-sm font-medium text-slate-600 hover:bg-slate-100 disabled:opacity-50"
			>
				Cancel
			</button>
			<button
				type="submit"
				disabled={isCreating}
				class="flex items-center gap-2 rounded-lg bg-slate-900 px-3 py-2 text-sm font-medium text-white hover:bg-slate-800 disabled:cursor-not-allowed disabled:opacity-70"
			>
				{#if isCreating}
					<Spinner class="text-white" />
				{/if}
				Create
			</button>
		</div>
	</form>
</Modal>

<ConfirmDialog
	open={tournamentPendingDelete !== null}
	title="Delete tournament"
	message={`Delete "${tournamentPendingDelete?.name}"? This removes all its matches and standings too.`}
	pending={isDeleting}
	onCancel={() => (tournamentPendingDeleteId = null)}
	onConfirm={() => deleteFormEl.requestSubmit()}
/>

<form
	bind:this={deleteFormEl}
	method="POST"
	action="?/delete"
	class="hidden"
	use:enhance={() => {
		isDeleting = true;
		return async ({ result, update }) => {
			isDeleting = false;
			tournamentPendingDeleteId = null;
			if (result.type === 'success') {
				toast.success('Tournament deleted');
			} else if (result.type === 'failure') {
				toast.error(getFailureMessage(result.data, 'Could not delete tournament'));
			}
			await update();
		};
	}}
>
	<input type="hidden" name="id" value={tournamentPendingDeleteId ?? ''} />
</form>
