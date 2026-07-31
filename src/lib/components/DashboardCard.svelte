<script>
	export let label = '';
	export let value = '';
	export let icon = '♟';
	export let href = null;
</script>

<svelte:element
	this={href ? 'a' : 'div'}
	href={href ?? undefined}
	class="card flex items-center gap-4 p-5 {href ? 'transition-transform hover:-translate-y-0.5 hover:shadow-lg' : ''}"
>
	<div class="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-felt-50 text-xl text-felt-700">
		{icon}
	</div>
	<div class="min-w-0">
		<p class="label mb-0">{label}</p>
		<p class="truncate font-display text-2xl font-semibold text-ink-900">{value}</p>
	</div>
</svelte:element>
