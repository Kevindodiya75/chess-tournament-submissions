<script>
	import { createEventDispatcher } from 'svelte';

	export let match;
	export let player1;
	export let player2;

	const dispatch = createEventDispatcher();

	$: isDecided = Boolean(match.winnerId);
</script>

<div class="card flex flex-col gap-3 p-4">
	<div class="flex items-center justify-between text-xs text-ink-700/50">
		<span>Round {match.round}</span>
		{#if match.isBye}
			<span class="rounded-full bg-gold-400/20 px-2 py-0.5 font-medium text-gold-600">Bye</span>
		{:else if isDecided}
			<span class="rounded-full bg-felt-50 px-2 py-0.5 font-medium text-felt-700">Completed</span>
		{:else}
			<span class="rounded-full bg-ivory-200 px-2 py-0.5 font-medium text-ink-700">Pending</span>
		{/if}
	</div>

	<div class="flex items-center justify-between gap-3">
		<div class="min-w-0 flex-1 rounded-lg p-2 {match.winnerId === player1?.id ? 'bg-felt-50' : ''}">
			<p class="truncate font-medium text-ink-900">{player1?.name ?? 'Unknown player'}</p>
			<p class="text-xs text-ink-700/60">{player1?.country ?? ''} · {player1?.rating ?? ''}</p>
		</div>
		<span class="shrink-0 text-xs font-semibold uppercase tracking-wide text-ink-700/40">vs</span>
		<div class="min-w-0 flex-1 rounded-lg p-2 text-right {match.winnerId === player2?.id ? 'bg-felt-50' : ''}">
			{#if match.isBye}
				<p class="text-ink-700/50">—</p>
			{:else}
				<p class="truncate font-medium text-ink-900">{player2?.name ?? 'Unknown player'}</p>
				<p class="text-xs text-ink-700/60">{player2?.country ?? ''} · {player2?.rating ?? ''}</p>
			{/if}
		</div>
	</div>

	{#if !match.isBye}
		<div class="flex items-center justify-between border-t border-ink-900/5 pt-3 text-sm">
			{#if isDecided}
				<span class="text-ink-700">
					Winner: <span class="font-semibold text-felt-700">{match.winnerId === player1?.id ? player1?.name : player2?.name}</span>
				</span>
			{:else}
				<span class="text-ink-700/50">Result not yet decided</span>
			{/if}
			{#if !isDecided}
				<button class="btn-primary px-3 py-1.5" on:click={() => dispatch('play', match)}>Play match</button>
			{/if}
		</div>
	{/if}
</div>
