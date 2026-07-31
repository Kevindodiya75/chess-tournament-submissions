<script>
	import { players } from '$lib/stores/players.js';
	import { matches } from '$lib/stores/matches.js';
	import { tournaments } from '$lib/stores/tournaments.js';
	import { buildRankings, podium } from '$lib/utils/ranking.js';
	import RankingCard from '$lib/components/RankingCard.svelte';

	let tournamentFilter = '';

	$: rankings = buildRankings($players, $matches, tournamentFilter || null);
	$: top3 = podium(rankings);
</script>

<svelte:head>
	<title>Rankings · Rook &amp; Ranks</title>
</svelte:head>

<div class="space-y-6">
	<div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
		<div>
			<h1 class="font-display text-2xl font-semibold text-ink-900 sm:text-3xl">Rankings</h1>
			<p class="mt-1 text-sm text-ink-700/60">Leaderboard based on total wins across recorded matches.</p>
		</div>
		<select class="input sm:max-w-xs" bind:value={tournamentFilter}>
			<option value="">All tournaments (overall)</option>
			{#each $tournaments as tournament}
				<option value={tournament.id}>{tournament.name}</option>
			{/each}
		</select>
	</div>

	<div class="grid grid-cols-1 gap-4 sm:grid-cols-3">
		<div class="order-2 sm:order-1 sm:mt-6"><RankingCard place={2} entry={top3.second} /></div>
		<div class="order-1 sm:order-2"><RankingCard place={1} entry={top3.first} /></div>
		<div class="order-3 sm:mt-6"><RankingCard place={3} entry={top3.third} /></div>
	</div>

	<div class="card overflow-hidden">
		<div class="overflow-x-auto">
			<table class="w-full text-left text-sm">
				<thead class="border-b border-ink-900/5 bg-ivory-100/60 text-xs uppercase tracking-wide text-ink-700/60">
					<tr>
						<th class="px-4 py-3">#</th>
						<th class="px-4 py-3">Player</th>
						<th class="px-4 py-3">Country</th>
						<th class="px-4 py-3">Wins</th>
						<th class="px-4 py-3">Losses</th>
						<th class="px-4 py-3">Rating</th>
					</tr>
				</thead>
				<tbody>
					{#each rankings as row, i (row.player.id)}
						<tr class="border-b border-ink-900/5 last:border-0 hover:bg-ivory-100/50">
							<td class="px-4 py-3 font-mono text-ink-700/60">{i + 1}</td>
							<td class="px-4 py-3 font-medium text-ink-900">{row.player.name}</td>
							<td class="px-4 py-3 text-ink-700">{row.player.country}</td>
							<td class="px-4 py-3 font-mono text-felt-700">{row.wins}</td>
							<td class="px-4 py-3 font-mono text-ink-700/60">{row.losses}</td>
							<td class="px-4 py-3 font-mono text-ink-700">{row.player.rating}</td>
						</tr>
					{:else}
						<tr>
							<td colspan="6" class="px-4 py-10 text-center text-ink-700/50">
								No results recorded yet. Play some matches to populate the leaderboard.
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	</div>
</div>
