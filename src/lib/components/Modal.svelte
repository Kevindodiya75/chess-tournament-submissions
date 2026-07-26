<script lang="ts">
	import { fade, scale } from 'svelte/transition';
	import type { Snippet } from 'svelte';

	type Props = {
		open: boolean;
		titleId: string;
		onClose: () => void;
		children: Snippet;
	};

	let { open, titleId, onClose, children }: Props = $props();

	let panelEl: HTMLDivElement | undefined = $state();
	let previouslyFocused: HTMLElement | null = null;

	// move focus into the dialog when it opens, and back to whatever
	// triggered it when it closes — without this, keyboard/screen-reader
	// users lose their place the moment a modal appears
	$effect(() => {
		if (open) {
			previouslyFocused = document.activeElement as HTMLElement | null;
			panelEl?.focus();
		} else {
			previouslyFocused?.focus();
		}
	});

	function handleKeydown(event: KeyboardEvent) {
		if (event.key === 'Escape') onClose();
	}

	function handleBackdropClick(event: MouseEvent) {
		if (event.target === event.currentTarget) onClose();
	}
</script>

{#if open}
	<div
		class="fixed inset-0 z-40 flex items-center justify-center bg-slate-900/40 px-4"
		transition:fade={{ duration: 150 }}
		onclick={handleBackdropClick}
		onkeydown={handleKeydown}
		role="presentation"
	>
		<div
			bind:this={panelEl}
			class="w-full max-w-sm rounded-xl bg-white p-6 shadow-lg outline-none"
			transition:scale={{ duration: 150, start: 0.95 }}
			role="dialog"
			aria-modal="true"
			aria-labelledby={titleId}
			tabindex="-1"
		>
			{@render children()}
		</div>
	</div>
{/if}
