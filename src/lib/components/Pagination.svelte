<script lang="ts">
	type Props = {
		currentPage: number;
		totalPages: number;
		onPageChange: (page: number) => void;
	};

	let { currentPage, totalPages, onPageChange }: Props = $props();
</script>

{#if totalPages > 1}
	<div class="flex items-center justify-center gap-1">
		<button
			onclick={() => onPageChange(currentPage - 1)}
			disabled={currentPage === 1}
			class="rounded-md px-3 py-1.5 text-sm text-slate-600 hover:bg-slate-100 disabled:opacity-30 disabled:hover:bg-transparent"
		>
			Prev
		</button>

		{#each Array(totalPages) as _, i}
			<button
				onclick={() => onPageChange(i + 1)}
				class="h-8 w-8 rounded-md text-sm {currentPage === i + 1
					? 'bg-slate-900 text-white'
					: 'text-slate-600 hover:bg-slate-100'}"
			>
				{i + 1}
			</button>
		{/each}

		<button
			onclick={() => onPageChange(currentPage + 1)}
			disabled={currentPage === totalPages}
			class="rounded-md px-3 py-1.5 text-sm text-slate-600 hover:bg-slate-100 disabled:opacity-30 disabled:hover:bg-transparent"
		>
			Next
		</button>
	</div>
{/if}
