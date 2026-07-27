<script>
	import RankingTable from './RankingTable.svelte';

	let { tournament, closeMatches } = $props();

	function getMatchTitle(match) {
		if (match.round === 'Semifinal') {
			return `Semifinal ${match.matchNumber}`;
		}

		return match.round;
	}
</script>

<section class="match-board">
	<div class="match-board-heading">
		<div>
			<p class="section-label">Tournament Results</p>
			<h3>{tournament.name}</h3>
			<p>View the final rankings and all recorded matches.</p>
		</div>

		<button
			class="secondary-button"
			type="button"
			onclick={closeMatches}
		>
			Close
		</button>
	</div>

	<RankingTable rankings={tournament.rankings} />

	<section class="matches-section">
		<div class="matches-heading">
			<p class="section-label">Match Results</p>
			<h3>Completed matches</h3>
			<p>All winners were selected randomly.</p>
		</div>

		{#if tournament.matches.length === 0}
			<div class="empty-state">
				<h3>No matches available</h3>
				<p>Start the tournament to generate match results.</p>
			</div>
		{:else}
			<div class="match-grid">
				{#each tournament.matches as match (match.id)}
					<article class="match-card">
						<div class="match-round">
							<span>{getMatchTitle(match)}</span>
							<small>Match {match.matchNumber}</small>
						</div>

						<div class="competitor">
							<div>
								<strong>{match.playerOne.name}</strong>
								<small>
									Rating: {match.playerOne.rating}
								</small>
							</div>

							{#if match.winner.id === match.playerOne.id}
								<span class="winner-label">Winner</span>
							{/if}
						</div>

						<div class="versus">VS</div>

						<div class="competitor">
							<div>
								<strong>{match.playerTwo.name}</strong>
								<small>
									Rating: {match.playerTwo.rating}
								</small>
							</div>

							{#if match.winner.id === match.playerTwo.id}
								<span class="winner-label">Winner</span>
							{/if}
						</div>

						<div class="match-winner">
							Winner:
							<strong>{match.winner.name}</strong>
						</div>
					</article>
				{/each}
			</div>
		{/if}
	</section>
</section>