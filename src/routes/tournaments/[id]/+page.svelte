<script lang="ts">
	import { enhance } from '$app/forms';
	import type { SubmitFunction } from '@sveltejs/kit';
	import { flip } from 'svelte/animate';
	import { toast } from '$lib/stores/toast';
	import Podium from '$lib/components/Podium.svelte';
	import ConfirmDialog from '$lib/components/ConfirmDialog.svelte';
	import StatusBadge from '$lib/components/StatusBadge.svelte';
	import { getFailureMessage } from '$lib/utils/form';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();

	let playerSearchQuery = $state('');
	let showGenerateRoundConfirm = $state(false);
	let isGeneratingRound = $state(false);
	let pendingRowPlayerId = $state<string | null>(null);
	let generateRoundFormEl: HTMLFormElement;

	const filteredAvailablePlayers = $derived(
		data.availablePlayers.filter((p) => {
			const query = playerSearchQuery.trim().toLowerCase();
			return !query || p.name.toLowerCase().includes(query);
		})
	);

	const nextRound = $derived(data.tournament.currentRound + 1);
	const isFinalRound = $derived(nextRound >= data.tournament.totalRounds);

	const canGenerateRound = $derived(
		data.tournament.status !== 'COMPLETED' &&
			data.tournament.currentRound < data.tournament.totalRounds &&
			data.tournament.participants.length >= 2
	);

	const resultLabels: Record<string, string> = {
		WHITE_WIN: '1 – 0',
		BLACK_WIN: '0 – 1',
		DRAW: '½ – ½',
		BYE: 'Bye'
	};

	const matchesByRound = $derived.by(() => {
		const groups = new Map<number, typeof data.tournament.matches>();
		for (const match of data.tournament.matches) {
			const existing = groups.get(match.round) ?? [];
			existing.push(match);
			groups.set(match.round, existing);
		}
		return [...groups.entries()].sort((a, b) => b[0] - a[0]);
	});

	const hasMatches = $derived(data.tournament.matches.length > 0);

	function handleActionResult(successMessage: string, onStart?: () => void): SubmitFunction {
		return () => {
			onStart?.();
			return async ({ result, update }) => {
				pendingRowPlayerId = null;
				if (result.type === 'success') {
					toast.success(successMessage);
				} else if (result.type === 'failure') {
					toast.error(getFailureMessage(result.data, 'Something went wrong'));
				}
				await update();
			};
		};
	}
</script>

<div class="mx-auto max-w-4xl px-6 py-10">
	<div class="flex flex-col items-start justify-between gap-4 sm:flex-row sm:items-center">
		<div>
			<div class="flex flex-wrap items-center gap-3">
				<h1 class="text-2xl font-semibold text-slate-900">{data.tournament.name}</h1>
				<StatusBadge status={data.tournament.status} />
			</div>
			{#if data.tournament.description}
				<p class="mt-1 text-sm text-slate-500">{data.tournament.description}</p>
			{/if}
			<p class="mt-1 text-sm text-slate-400">
				Round {data.tournament.currentRound} of {data.tournament.totalRounds}
			</p>
		</div>
		<div class="flex items-center gap-2">
			<button
				onclick={() => (showGenerateRoundConfirm = true)}
				disabled={!canGenerateRound}
				class="rounded-lg bg-slate-900 px-4 py-2 text-sm font-medium text-white hover:bg-slate-800 disabled:cursor-not-allowed disabled:bg-slate-300"
			>
				Generate Round {nextRound}
			</button>
			<a
				href="/tournaments/{data.tournament.id}/edit"
				class="rounded-lg px-3 py-2 text-sm font-medium text-slate-600 hover:bg-slate-100"
			>
				Edit
			</a>
		</div>
	</div>

	{#if hasMatches}
		<div class="mt-8">
			<Podium standings={data.standings} />
		</div>
	{/if}

	<div class="mt-8 grid grid-cols-1 gap-6 md:grid-cols-2">
		<section class="rounded-xl bg-white p-5 shadow-sm">
			<h2 class="text-sm font-semibold text-slate-900">
				Standings ({data.standings.length})
			</h2>

			{#if data.standings.length === 0}
				<p class="mt-4 text-sm text-slate-400">No players added yet.</p>
			{:else}
				<ul class="mt-4 divide-y divide-slate-100">
					{#each data.standings as entry (entry.id)}
						<li class="flex items-center justify-between py-2 text-sm" animate:flip={{ duration: 200 }}>
							<div class="flex items-center gap-2">
								<span class="w-5 text-slate-400">{entry.rank}</span>
								<span class="font-medium text-slate-900">{entry.player.name}</span>
								<span class="text-slate-400">{entry.player.rating}</span>
							</div>
							<div class="flex items-center gap-3">
								<span class="text-slate-500">{entry.points} pts</span>
								<form
									method="POST"
									action="?/removePlayer"
									use:enhance={handleActionResult('Player removed', () => (pendingRowPlayerId = entry.playerId))}
								>
									<input type="hidden" name="playerId" value={entry.playerId} />
									<button
										type="submit"
										disabled={pendingRowPlayerId === entry.playerId}
										class="text-red-500 hover:text-red-700 disabled:opacity-40"
									>
										Remove
									</button>
								</form>
							</div>
						</li>
					{/each}
				</ul>
			{/if}
		</section>

		<section class="rounded-xl bg-white p-5 shadow-sm">
			<h2 class="text-sm font-semibold text-slate-900">Add Players</h2>
			<label for="available-player-search" class="sr-only">Search available players by name</label>
			<input
				id="available-player-search"
				type="search"
				bind:value={playerSearchQuery}
				placeholder="Search players…"
				class="mt-3 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-slate-500 focus:ring-1 focus:ring-slate-500 focus:outline-none"
			/>

			{#if filteredAvailablePlayers.length === 0}
				<p class="mt-4 text-sm text-slate-400">
					{data.availablePlayers.length === 0
						? 'All registered players are already in this tournament.'
						: 'No players match your search.'}
				</p>
			{:else}
				<ul class="mt-3 max-h-80 divide-y divide-slate-100 overflow-y-auto">
					{#each filteredAvailablePlayers as player (player.id)}
						<li class="flex items-center justify-between py-2 text-sm" animate:flip={{ duration: 200 }}>
							<div>
								<span class="font-medium text-slate-900">{player.name}</span>
								<span class="ml-2 text-slate-400">{player.rating}</span>
							</div>
							<form
								method="POST"
								action="?/addPlayer"
								use:enhance={handleActionResult('Player added', () => (pendingRowPlayerId = player.id))}
							>
								<input type="hidden" name="playerId" value={player.id} />
								<button
									type="submit"
									disabled={pendingRowPlayerId === player.id}
									class="text-slate-600 hover:text-slate-900 disabled:opacity-40"
								>
									Add
								</button>
							</form>
						</li>
					{/each}
				</ul>
			{/if}
		</section>
	</div>

	{#if matchesByRound.length > 0}
		<section class="mt-6 rounded-xl bg-white p-5 shadow-sm">
			<h2 class="text-sm font-semibold text-slate-900">Match History</h2>
			<div class="mt-4 space-y-5">
				{#each matchesByRound as [round, matches] (round)}
					<div>
						<h3 class="text-xs font-medium tracking-wide text-slate-400 uppercase">Round {round}</h3>
						<ul class="mt-2 divide-y divide-slate-100">
							{#each matches as match (match.id)}
								<li class="flex items-center justify-between py-2 text-sm">
									{#if match.blackPlayer}
										<span class="text-slate-700">
											{match.whitePlayer.name} <span class="text-slate-400">vs</span>
											{match.blackPlayer.name}
										</span>
									{:else}
										<span class="text-slate-700">{match.whitePlayer.name}</span>
									{/if}
									<span class="font-medium text-slate-500">{resultLabels[match.result]}</span>
								</li>
							{/each}
						</ul>
					</div>
				{/each}
			</div>
		</section>
	{/if}
</div>

<ConfirmDialog
	open={showGenerateRoundConfirm}
	title="Generate Round {nextRound}"
	message={isFinalRound
		? `This is the final round — the tournament will be marked COMPLETED once results are in.`
		: `Pairings and results for round ${nextRound} will be generated automatically and can't be undone.`}
	confirmLabel="Generate"
	variant="primary"
	pending={isGeneratingRound}
	onCancel={() => (showGenerateRoundConfirm = false)}
	onConfirm={() => generateRoundFormEl.requestSubmit()}
/>

<form
	bind:this={generateRoundFormEl}
	method="POST"
	action="?/generateRound"
	class="hidden"
	use:enhance={() => {
		isGeneratingRound = true;
		return async ({ result, update }) => {
			isGeneratingRound = false;
			showGenerateRoundConfirm = false;
			if (result.type === 'success') {
				toast.success(`Round ${nextRound} generated`);
			} else if (result.type === 'failure') {
				toast.error(getFailureMessage(result.data, 'Could not generate round'));
			}
			await update();
		};
	}}
></form>
