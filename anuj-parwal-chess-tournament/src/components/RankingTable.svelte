<script>
	let { rankings = [] } = $props();

	function getMedal(position) {
		if (position === 1) {
			return '🥇';
		}

		if (position === 2) {
			return '🥈';
		}

		return '🥉';
	}

	function getPositionName(position) {
		if (position === 1) {
			return 'First Place';
		}

		if (position === 2) {
			return 'Second Place';
		}

		return 'Third Place';
	}
</script>

<section class="ranking-section">
	<div class="ranking-heading">
		<div>
			<p class="section-label">Final Rankings</p>
			<h3>Tournament winners</h3>
			<p>The final top three positions are shown below.</p>
		</div>
	</div>

	{#if rankings.length === 0}
		<div class="empty-state">
			<h3>No rankings available</h3>
			<p>Complete the tournament to generate rankings.</p>
		</div>
	{:else}
		<div class="ranking-grid">
			{#each rankings as ranking (ranking.position)}
				<article
					class="ranking-card"
					class:first-place={ranking.position === 1}
				>
					<div class="medal">
						{getMedal(ranking.position)}
					</div>

					<div class="ranking-details">
						<span class="position-name">
							{getPositionName(ranking.position)}
						</span>

						<h4>{ranking.player.name}</h4>

						<p>Rating: {ranking.player.rating}</p>
					</div>

					<span class="position-number">
						#{ranking.position}
					</span>
				</article>
			{/each}
		</div>
	{/if}
</section>