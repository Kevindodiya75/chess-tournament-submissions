<script>
	import { tournaments } from '$lib/stores/tournaments.js';
	import { players } from '$lib/stores/players.js';
	import { matches, generateMatches, playMatch, playAllPending } from '$lib/stores/matches.js';
	import MatchCard from '$lib/components/MatchCard.svelte';

	let selectedTournamentId = '';

	$: selectedTournament = $tournaments.find((t) => t.id === selectedTournamentId) ?? null;

	$: tournamentMatches = $matches
		.filter((m) => m.tournamentId === selectedTournamentId)
		.sort((a, b) => b.round - a.round);

	$: rounds = [...new Set(tournamentMatches.map((m) => m.round))].sort((a, b) => b - a);

	$: hasPendingRoundInProgress =
		selectedTournament && tournamentMatches.some((m) => m.round === rounds[0] && !m.isBye && !m.winnerId);

	function playerById(id) {
		return $players.find((p) => p.id === id) ?? null;
	}

	function handleGenerate() {
		if (!selectedTournament) return;
		generateMatches(selectedTournament.id, selectedTournament.playerIds);
	}

	function handlePlayAll() {
		if (!selectedTournament) return;
		playAllPending(selectedTournament.id);
	}
</script>

<svelte:head>
	<title>Matches · Rook &amp; Ranks</title>
</svelte:head>

<div class="space-y-6">
	<div>
		<h1 class="font-display text-2xl font-semibold text-ink-900 sm:text-3xl">Matches</h1>
		<p class="mt-1 text-sm text-ink-700/60">Pick a tournament, shuffle the field, and record results round by round.</p>
	</div>

	<div class="card flex flex-col gap-4 p-5 sm:flex-row sm:items-end sm:justify-between">
		<div class="w-full sm:max-w-sm">
			<label class="label" for="tournament-select">Tournament</label>
			<select id="tournament-select" class="input" bind:value={selectedTournamentId}>
				<option value="">Select a tournament...</option>
				{#each $tournaments as tournament}
					<option value={tournament.id}>{tournament.name} ({tournament.playerIds.length} players)</option>
				{/each}
			</select>
		</div>

		{#if selectedTournament}
			<div class="flex gap-3">
				<button
					class="btn-secondary"
					on:click={handlePlayAll}
					disabled={!hasPendingRoundInProgress}
				>
					Play all pending
				</button>
				<button
					class="btn-primary"
					on:click={handleGenerate}
					disabled={selectedTournament.playerIds.length < 2 || hasPendingRoundInProgress}
				>
					Generate next round
				</button>
			</div>
		{/if}
	</div>

	{#if !selectedTournament}
		<div class="card p-10 text-center text-ink-700/50">Select a tournament above to view or generate matches.</div>
	{:else if selectedTournament.playerIds.length < 2}
		<div class="card p-10 text-center text-ink-700/50">
			This tournament needs at least 2 registered players before matches can be generated. Head to the
			<a href="/tournaments" class="text-felt-700 underline">Tournaments</a> page to add players.
		</div>
	{:else if tournamentMatches.length === 0}
		<div class="card p-10 text-center text-ink-700/50">No matches yet. Click "Generate next round" to shuffle the field.</div>
	{:else}
		{#each rounds as round}
			<div class="space-y-3">
				<h2 class="font-display text-lg font-semibold text-ink-900">Round {round}</h2>
				<div class="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
					{#each tournamentMatches.filter((m) => m.round === round) as match (match.id)}
						<MatchCard
							{match}
							player1={playerById(match.player1Id)}
							player2={playerById(match.player2Id)}
							on:play={(e) => playMatch(e.detail.id)}
						/>
					{/each}
				</div>
			</div>
		{/each}
	{/if}
</div>
