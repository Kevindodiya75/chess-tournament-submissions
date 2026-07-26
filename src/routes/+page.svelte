<script lang="ts">
	import StatCard from '$lib/components/StatCard.svelte';
	import StatusBadge from '$lib/components/StatusBadge.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
</script>

<div class="mx-auto max-w-4xl px-6 py-10">
	<h1 class="text-2xl font-semibold text-slate-900">Dashboard</h1>

	<div class="mt-6 grid grid-cols-2 gap-4 md:grid-cols-4">
		<StatCard label="Total Players" value={data.stats.totalPlayers} />
		<StatCard label="Total Tournaments" value={data.stats.totalTournaments} />
		<StatCard label="Active" value={data.stats.activeTournaments} />
		<StatCard label="Completed" value={data.stats.completedTournaments} />
	</div>

	<div class="mt-8 rounded-xl bg-white p-5 shadow-sm">
		<div class="flex items-center justify-between">
			<h2 class="text-sm font-semibold text-slate-900">Recent Tournaments</h2>
			<a href="/tournaments" class="text-sm text-slate-500 hover:text-slate-900">View all →</a>
		</div>

		{#if data.recentTournaments.length === 0}
			<p class="mt-4 text-sm text-slate-400">
				No tournaments yet — create one to get started.
			</p>
		{:else}
			<ul class="mt-4 divide-y divide-slate-100">
				{#each data.recentTournaments as tournament (tournament.id)}
					<li class="flex items-center justify-between py-2.5 text-sm">
						<a href="/tournaments/{tournament.id}" class="font-medium text-slate-900 hover:underline">
							{tournament.name}
						</a>
						<div class="flex items-center gap-3">
							<span class="text-slate-400">{tournament._count.participants} players</span>
							<StatusBadge status={tournament.status} />
						</div>
					</li>
				{/each}
			</ul>
		{/if}
	</div>
</div>
