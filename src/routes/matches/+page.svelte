<script>
	import { onMount } from 'svelte';
	import { loadPlayers } from '$lib/playerStorage';
	import { loadTournaments } from '$lib/tournamentStorage';
	import { loadMatches, saveMatches, generateMatchId } from '$lib/matchStorage';
	import MatchTable from '$lib/MatchTable.svelte';

	let players = $state([]);
	let tournaments = $state([]);
	let matches = $state([]);
	let selectedTournamentId = $state('');

	onMount(() => {
		players = loadPlayers();
		tournaments = loadTournaments();
		matches = loadMatches();
		if (tournaments.length > 0 && !selectedTournamentId) {
			selectedTournamentId = tournaments[0].id;
		}
	});

	function getSelectedTournament() {
		return tournaments.find((item) => item.id === selectedTournamentId) ?? null;
	}

	function getTournamentPlayers(tournament) {
		return players.filter((player) => tournament?.registeredPlayers?.includes(player.id));
	}

	function createRandomMatch() {
		if (tournaments.length === 0) return alert('Create a tournament first.');
		const selectedTournament = getSelectedTournament();
		if (!selectedTournament) return alert('Select a tournament first.');

		const pool = getTournamentPlayers(selectedTournament);
		if (pool.length < 2) return alert('A tournament needs at least 2 registered players.');

		const shuffled = [...pool].sort(() => Math.random() - 0.5);
		const [playerA, playerB] = [shuffled[0], shuffled[1]];
		const winner = Math.random() < 0.5 ? playerA : playerB;
		const loser = winner.id === playerA.id ? playerB : playerA;

		const result = {
			id: generateMatchId(),
			tournamentId: selectedTournament.id,
			tournamentName: selectedTournament.name,
			playerA: playerA.id,
			playerB: playerB.id,
			winner: winner.id,
			loser: loser.id,
			date: new Date().toISOString()
		};

		matches = [result, ...matches];
		saveMatches(matches);
	}

	function deleteMatch(id) {
		matches = matches.filter((match) => match.id !== id);
		saveMatches(matches);
	}
</script>

<section class="page-shell">
	<header>
		<div>
			<h1>Matches</h1>
			<p>Generate random pairings and save match results.</p>
		</div>

		<div class="match-controls">
			<label>
				<span>Choose tournament</span>
				<select bind:value={selectedTournamentId}>
					{#each tournaments as tournament}
						<option value={tournament.id}>{tournament.name}</option>
					{/each}
				</select>
			</label>

			<div class="player-count">
				<span>Players registered:</span>
				<strong>{getTournamentPlayers(getSelectedTournament()).length}</strong>
			</div>
			<button class="primary-action" onclick={createRandomMatch}>Generate match</button>
		</div>
	</header>

	<MatchTable {matches} {players} onDelete={deleteMatch} />
</section>

<style>
	.page-shell {
		display: grid;
		gap: 1.5rem;
	}

	header {
		display: grid;
		gap: 1rem;
	}

	.match-controls {
		display: grid;
		grid-template-columns: minmax(180px, 1fr) minmax(160px, auto) auto;
		gap: 0.75rem;
		align-items: end;
	}

	.match-controls label {
		display: grid;
		gap: 0.5rem;
	}

	.match-controls select {
		padding: 0.9rem 1rem;
		border: 1px solid #d1d5db;
		border-radius: 0.85rem;
		background: #f9fafb;
		font-size: 0.95rem;
	}

	.player-count {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		color: #374151;
	}

	header {
		display: grid;
		gap: 1rem;
	}

	header h1 {
		margin: 0;
		font-size: 2rem;
	}

	header p {
		margin: 0.5rem 0 0;
		color: #4b5563;
	}

	.primary-action {
		padding: 0.9rem 1.4rem;
		border: none;
		border-radius: 999px;
		font-weight: 700;
		background: #2563eb;
		color: #ffffff;
		cursor: pointer;
	}

	.primary-action:hover {
		background: #1d4ed8;
	}
</style>
