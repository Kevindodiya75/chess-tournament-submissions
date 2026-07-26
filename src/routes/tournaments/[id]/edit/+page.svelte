<script lang="ts">
	import { enhance } from '$app/forms';
	import TournamentForm from '$lib/components/TournamentForm.svelte';
	import Spinner from '$lib/components/Spinner.svelte';
	import { toast } from '$lib/stores/toast';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	let isSaving = $state(false);
</script>

<div class="mx-auto max-w-md px-6 py-10">
	<div class="rounded-xl bg-white p-6 shadow-sm">
		<h1 class="text-lg font-semibold text-slate-900">Edit Tournament</h1>

		<form
			method="POST"
			use:enhance={() => {
				isSaving = true;
				return async ({ result, update }) => {
					isSaving = false;
					if (result.type === 'failure') {
						toast.error('Check the highlighted fields');
					}
					await update();
				};
			}}
			class="mt-4"
		>
			<TournamentForm
				values={form?.values ?? data.tournament}
				errors={form?.errors}
				disableTotalRounds
			/>

			<div class="mt-6 flex justify-end gap-2">
				<a
					href="/tournaments/{data.tournament.id}"
					class="rounded-lg px-3 py-2 text-sm font-medium text-slate-600 hover:bg-slate-100"
				>
					Cancel
				</a>
				<button
					type="submit"
					disabled={isSaving}
					class="flex items-center gap-2 rounded-lg bg-slate-900 px-3 py-2 text-sm font-medium text-white hover:bg-slate-800 disabled:cursor-not-allowed disabled:opacity-70"
				>
					{#if isSaving}
						<Spinner class="text-white" />
					{/if}
					Save Changes
				</button>
			</div>
		</form>
	</div>
</div>
