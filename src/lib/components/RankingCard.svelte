<script>
	export let place = 1;
	export let entry = null;

	const medals = { 1: '🥇', 2: '🥈', 3: '🥉' };
	const labels = { 1: 'First place', 2: 'Second place', 3: 'Third place' };

	$: accent =
		place === 1
			? 'border-gold-500/40 bg-gold-400/10'
			: place === 2
				? 'border-ink-900/10 bg-ivory-100'
				: 'border-felt-500/20 bg-felt-50';
</script>

<div class="card flex flex-col items-center gap-2 border p-6 text-center {accent}">
	<span class="text-4xl">{medals[place]}</span>
	<p class="text-xs font-medium uppercase tracking-wide text-ink-700/60">{labels[place]}</p>
	{#if entry}
		<p class="font-display text-lg font-semibold text-ink-900">{entry.player.name}</p>
		<p class="text-sm text-ink-700/60">{entry.player.country}</p>
		<p class="font-mono text-sm text-ink-700">
			{entry.wins} win{entry.wins === 1 ? '' : 's'} · rating {entry.player.rating}
		</p>
	{:else}
		<p class="text-sm text-ink-700/40">No results yet</p>
	{/if}
</div>
