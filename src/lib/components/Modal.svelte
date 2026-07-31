<script>
	import { createEventDispatcher } from 'svelte';

	export let open = false;
	export let title = '';

	const dispatch = createEventDispatcher();

	function close() {
		dispatch('close');
	}

	function handleBackdropKeydown(event) {
		if (event.key === 'Escape') close();
	}
</script>

{#if open}
	<div class="fixed inset-0 z-50 flex items-center justify-center p-4">
		<div
			class="absolute inset-0 bg-ink-900/50 backdrop-blur-sm"
			on:click={close}
			on:keydown={handleBackdropKeydown}
			role="button"
			tabindex="-1"
			aria-label="Close dialog"
		/>
		<div class="card relative w-full max-w-lg p-6" role="dialog" aria-modal="true" aria-labelledby="modal-title">
			<div class="mb-4 flex items-start justify-between gap-4">
				<h2 id="modal-title" class="font-display text-xl font-semibold text-ink-900">{title}</h2>
				<button
					class="rounded-md p-1 text-ink-700/60 hover:bg-ivory-200 hover:text-ink-900"
					on:click={close}
					aria-label="Close"
				>
					✕
				</button>
			</div>
			<slot />
		</div>
	</div>
{/if}
