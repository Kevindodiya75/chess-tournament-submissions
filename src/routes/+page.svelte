<script>
	import { players } from '$lib/stores/players.js';
	import { tournaments } from '$lib/stores/tournaments.js';
	import { matches } from '$lib/stores/matches.js';
	import { buildRankings } from '$lib/utils/ranking.js';
	import DashboardCard from '$lib/components/DashboardCard.svelte';

	$: rankings = buildRankings($players, $matches);
	$: champion = rankings.find((row) => row.wins > 0) ?? null;
</script>

<svelte:head>
	<title>Dashboard · Rook &amp; Ranks</title>
</svelte:head>

<div class="space-y-8">
	<div>
		<h1 class="font-display text-2xl font-semibold text-ink-900 sm:text-3xl">Dashboard</h1>
		<p class="mt-1 text-sm text-ink-700/60">An overview of everything happening across your tournaments.</p>
	</div>

	<div class="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
		<DashboardCard label="Total players" value={$players.length} icon="♟" href="/players" />
		<DashboardCard label="Total tournaments" value={$tournaments.length} icon="♜" href="/tournaments" />
		<DashboardCard label="Total matches" value={$matches.length} icon="♞" href="/matches" />
		<DashboardCard label="Champion" value={champion ? champion.player.name : '—'} icon="♛" href="/rankings" />
	</div>

	<div class="card p-6">
		<h2 class="mb-4 font-display text-lg font-semibold text-ink-900">Quick actions</h2>
		<div class="grid grid-cols-1 gap-3 sm:grid-cols-3">
			<a href="/players" class="btn-secondary w-full justify-start px-4 py-3 text-left">
				<span class="mr-2">➕</span> Add a new player
			</a>
			<a href="/tournaments" class="btn-secondary w-full justify-start px-4 py-3 text-left">
				<span class="mr-2">🏆</span> Create a tournament
			</a>
			<a href="/matches" class="btn-secondary w-full justify-start px-4 py-3 text-left">
				<span class="mr-2">🎲</span> Generate matches
			</a>
		</div>
	</div>
</div>
