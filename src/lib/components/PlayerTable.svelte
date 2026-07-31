<script>
	import { createEventDispatcher } from 'svelte';

	export let players = [];

	const dispatch = createEventDispatcher();

	let search = '';
	let sortKey = 'name';
	let sortDir = 1;

	function sortBy(key) {
		if (sortKey === key) {
			sortDir *= -1;
		} else {
			sortKey = key;
			sortDir = 1;
		}
	}

	$: filtered = players.filter(
		(p) =>
			p.name.toLowerCase().includes(search.toLowerCase()) || p.country.toLowerCase().includes(search.toLowerCase())
	);

	$: sorted = [...filtered].sort((a, b) => {
		const aVal = a[sortKey];
		const bVal = b[sortKey];
		if (typeof aVal === 'string') return aVal.localeCompare(bVal) * sortDir;
		return (aVal - bVal) * sortDir;
	});

	const columns = [
		{ key: 'name', label: 'Name' },
		{ key: 'country', label: 'Country' },
		{ key: 'age', label: 'Age' },
		{ key: 'rating', label: 'Rating' }
	];
</script>

<div class="card overflow-hidden">
	<div class="flex flex-col gap-3 border-b border-ink-900/5 p-4 sm:flex-row sm:items-center sm:justify-between">
		<input class="input sm:max-w-xs" placeholder="Search by name or country..." bind:value={search} />
		<span class="text-sm text-ink-700/60">{sorted.length} player{sorted.length === 1 ? '' : 's'}</span>
	</div>

	<div class="overflow-x-auto">
		<table class="w-full text-left text-sm">
			<thead class="border-b border-ink-900/5 bg-ivory-100/60 text-xs uppercase tracking-wide text-ink-700/60">
				<tr>
					{#each columns as col}
						<th class="cursor-pointer select-none px-4 py-3" on:click={() => sortBy(col.key)}>
							{col.label} {sortKey === col.key ? (sortDir === 1 ? '↑' : '↓') : ''}
						</th>
					{/each}
					<th class="px-4 py-3 text-right">Actions</th>
				</tr>
			</thead>
			<tbody>
				{#each sorted as player (player.id)}
					<tr class="border-b border-ink-900/5 last:border-0 hover:bg-ivory-100/50">
						<td class="px-4 py-3 font-medium text-ink-900">{player.name}</td>
						<td class="px-4 py-3 text-ink-700">{player.country}</td>
						<td class="px-4 py-3 text-ink-700">{player.age}</td>
						<td class="px-4 py-3 font-mono text-ink-700">{player.rating}</td>
						<td class="px-4 py-3 text-right">
							<div class="flex justify-end gap-2">
								<button class="btn-secondary px-3 py-1.5" on:click={() => dispatch('edit', player)}>Edit</button>
								<button class="btn-danger px-3 py-1.5" on:click={() => dispatch('delete', player)}>Delete</button>
							</div>
						</td>
					</tr>
				{:else}
					<tr>
						<td colspan="5" class="px-4 py-10 text-center text-ink-700/50">
							No players yet. Add your first player to get started.
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
	</div>
</div>
