<script>
	export let onMenuClick = () => {};
</script>

<header class="sticky top-0 z-30 border-b border-ink-900/5 bg-ivory-50/90 backdrop-blur">
	<div class="flex h-16 items-center justify-between px-4 sm:px-6">
		<div class="flex items-center gap-3">
			<button
				class="rounded-md p-2 text-ink-800 hover:bg-ivory-200 lg:hidden"
				on:click={onMenuClick}
				aria-label="Toggle navigation"
			>
				<svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
					<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16" />
				</svg>
			</button>
			<span class="font-display text-lg font-semibold tracking-tight text-ink-900 lg:hidden">
				Rook &amp; Ranks
			</span>
		</div>

		<div class="hidden items-center gap-2 text-sm text-ink-700/70 lg:flex">
			<span class="h-2 w-2 rounded-full bg-felt-500"></span>
			Data is saved locally in this browser
		</div>
	</div>
</header>
