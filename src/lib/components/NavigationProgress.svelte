<script lang="ts">
	import { navigating } from '$app/state';
	import { fade } from 'svelte/transition';
</script>

{#if navigating.to}
	<div class="fixed inset-x-0 top-0 z-50 h-0.5 overflow-hidden bg-slate-100" transition:fade={{ duration: 150 }}>
		<div class="h-full w-1/3 animate-[progress_1s_ease-in-out_infinite] bg-slate-900"></div>
	</div>
{/if}

<style>
	@keyframes progress {
		0% {
			transform: translateX(-100%);
		}
		100% {
			transform: translateX(300%);
		}
	}
</style>
