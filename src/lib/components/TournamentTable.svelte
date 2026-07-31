<script>
	import { createEventDispatcher } from 'svelte';

	export let tournaments = [];

	const dispatch = createEventDispatcher();

	let search = '';

	$: filtered = tournaments.filter(
		(t) =>
			t.name.toLowerCase().includes(search.toLowerCase()) || t.location.toLowerCase().includes(search.toLowerCase())
	);

	function formatDate(value) {
		if (!value) return '—';
		return new Date(value).toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: 'numeric' });
	}
</script>

<div class="card overflow-hidden">
	<div class="flex flex-col gap-3 border-b border-ink-900/5 p-4 sm:flex-row sm:items-center sm:justify-between">
		<input class="input sm:max-w-xs" placeholder="Search by name or location..." bind:value={search} />
		<span class="text-sm text-ink-700/60">{filtered.length} tournament{filtered.length === 1 ? '' : 's'}</span>
	</div>

	<div class="overflow-x-auto">
		<table class="w-full text-left text-sm">
			<thead class="border-b border-ink-900/5 bg-ivory-100/60 text-xs uppercase tracking-wide text-ink-700/60">
				<tr>
					<th class="px-4 py-3">Name</th>
					<th class="px-4 py-3">Location</th>
					<th class="px-4 py-3">Dates</th>
					<th class="px-4 py-3">Players</th>
					<th class="px-4 py-3 text-right">Actions</th>
				</tr>
			</thead>
			<tbody>
				{#each filtered as tournament (tournament.id)}
					<tr class="border-b border-ink-900/5 last:border-0 hover:bg-ivory-100/50">
						<td class="px-4 py-3 font-medium text-ink-900">{tournament.name}</td>
						<td class="px-4 py-3 text-ink-700">{tournament.location}</td>
						<td class="px-4 py-3 text-ink-700">{formatDate(tournament.startDate)} – {formatDate(tournament.endDate)}</td>
						<td class="px-4 py-3 text-ink-700">{tournament.playerIds.length}</td>
						<td class="px-4 py-3 text-right">
							<div class="flex flex-wrap justify-end gap-2">
								<button class="btn-secondary px-3 py-1.5" on:click={() => dispatch('manage', tournament)}>
									Players
								</button>
								<button class="btn-secondary px-3 py-1.5" on:click={() => dispatch('edit', tournament)}>Edit</button>
								<button class="btn-danger px-3 py-1.5" on:click={() => dispatch('delete', tournament)}>Delete</button>
							</div>
						</td>
					</tr>
				{:else}
					<tr>
						<td colspan="5" class="px-4 py-10 text-center text-ink-700/50">
							No tournaments yet. Create one to start registering players.
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
	</div>
</div>
