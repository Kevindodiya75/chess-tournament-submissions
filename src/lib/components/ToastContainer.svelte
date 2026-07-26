<script lang="ts">
	import { toast } from '$lib/stores/toast';
	import { fly, fade } from 'svelte/transition';
	import { flip } from 'svelte/animate';

	const variantStyles = {
		success: 'bg-emerald-50 text-emerald-800 border-emerald-200',
		error: 'bg-red-50 text-red-800 border-red-200',
		info: 'bg-slate-800 text-white border-slate-700'
	};
</script>

<div class="pointer-events-none fixed inset-x-0 top-4 z-50 flex flex-col items-center gap-2">
	{#each $toast as item (item.id)}
		<div
			animate:flip={{ duration: 150 }}
			in:fly={{ y: -12, duration: 200 }}
			out:fade={{ duration: 150 }}
			class="pointer-events-auto flex items-center gap-3 rounded-lg border px-4 py-2.5 text-sm shadow-md {variantStyles[
				item.variant
			]}"
		>
			<span>{item.message}</span>
			<button
				onclick={() => toast.dismiss(item.id)}
				class="text-current/60 hover:text-current"
				aria-label="Dismiss notification"
			>
				✕
			</button>
		</div>
	{/each}
</div>
