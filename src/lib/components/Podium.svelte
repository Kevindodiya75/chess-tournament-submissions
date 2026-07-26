<script lang="ts">
	type PodiumEntry = {
		rank: number;
		points: number;
		player: { name: string; rating: number };
	};

	type Props = {
		standings: PodiumEntry[];
	};

	let { standings }: Props = $props();

	const first = $derived(standings.find((s) => s.rank === 1));
	const second = $derived(standings.find((s) => s.rank === 2));
	const third = $derived(standings.find((s) => s.rank === 3));

	const medalStyles: Record<number, string> = {
		1: 'bg-amber-50 border-amber-200 text-amber-700',
		2: 'bg-slate-50 border-slate-200 text-slate-600',
		3: 'bg-orange-50 border-orange-200 text-orange-700'
	};
</script>

<div class="grid grid-cols-3 gap-3">
	{#each [second, first, third] as entry, i (entry?.player.name ?? i)}
		<!-- rendered in 2nd-1st-3rd order so 1st place sits taller in the middle -->
		<div
			class="flex flex-col items-center rounded-xl border p-4 {entry
				? medalStyles[entry.rank]
				: 'border-slate-100 bg-slate-50 text-slate-300'} {entry?.rank === 1 ? '-mt-3' : ''}"
		>
			<span class="text-xs font-semibold tracking-wide uppercase opacity-70">
				{entry ? `#${entry.rank}` : '—'}
			</span>
			{#if entry}
				<span class="mt-1 text-center text-sm font-semibold">{entry.player.name}</span>
				<span class="mt-0.5 text-xs opacity-70">{entry.points} pts · {entry.player.rating}</span>
			{:else}
				<span class="mt-1 text-sm">—</span>
			{/if}
		</div>
	{/each}
</div>
