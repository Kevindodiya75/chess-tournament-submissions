<script>
	import TournamentForm from './TournamentForm.svelte';
	import TournamentList from './TournamentList.svelte';
	import MatchBoard from './MatchBoard.svelte';
	import { createTournamentMatches } from '../lib/tournament.js';

	let {
		players,
		tournaments = $bindable([])
	} = $props();

	let tournamentName = $state('');
	let tournamentDate = $state('');
	let selectedPlayerIds = $state([]);
	let editingId = $state(null);
	let activeTournamentId = $state(null);
	let message = $state('');
	let messageType = $state('success');

	let activeTournament = $derived(
		tournaments.find(
			(tournament) => tournament.id === activeTournamentId
		)
	);

	function clearTournamentForm() {
		tournamentName = '';
		tournamentDate = '';
		selectedPlayerIds = [];
		editingId = null;
	}

	function showMessage(text, type = 'success') {
		message = text;
		messageType = type;
	}

	function saveTournament(event) {
		event.preventDefault();

		const cleanName = tournamentName.trim();

		if (!cleanName || !tournamentDate) {
			showMessage(
				'Please enter the tournament name and date.',
				'error'
			);
			return;
		}

		if (selectedPlayerIds.length !== 4) {
			showMessage(
				'Please select exactly four players.',
				'error'
			);
			return;
		}

		const nameAlreadyExists = tournaments.some(
			(tournament) =>
				tournament.name.toLowerCase() === cleanName.toLowerCase() &&
				tournament.id !== editingId
		);

		if (nameAlreadyExists) {
			showMessage(
				'A tournament with this name already exists.',
				'error'
			);
			return;
		}

		if (editingId !== null) {
			tournaments = tournaments.map((tournament) =>
				tournament.id === editingId
					? {
							...tournament,
							name: cleanName,
							date: tournamentDate,
							playerIds: [...selectedPlayerIds]
						}
					: tournament
			);

			clearTournamentForm();
			showMessage('Tournament updated successfully.');
			return;
		}

		const newTournament = {
			id: Date.now(),
			name: cleanName,
			date: tournamentDate,
			playerIds: [...selectedPlayerIds],
			status: 'Upcoming',
			matches: [],
			rankings: []
		};

		tournaments = [...tournaments, newTournament];

		clearTournamentForm();
		showMessage('Tournament created successfully.');
	}

	function editTournament(tournament) {
		if (tournament.status === 'Completed') {
			showMessage(
				'A completed tournament cannot be edited.',
				'error'
			);
			return;
		}

		tournamentName = tournament.name;
		tournamentDate = tournament.date;
		selectedPlayerIds = [...tournament.playerIds];
		editingId = tournament.id;

		showMessage(`Editing ${tournament.name}`);
	}

	function startTournament(tournament) {
		const selectedPlayers = tournament.playerIds
			.map((playerId) =>
				players.find((player) => player.id === playerId)
			)
			.filter(Boolean);

		if (selectedPlayers.length !== 4) {
			showMessage(
				'The tournament must contain four available players.',
				'error'
			);
			return;
		}

		const shouldStart = confirm(
			`Start ${tournament.name}? Match winners will be selected randomly.`
		);

		if (!shouldStart) {
			return;
		}

		try {
			const result = createTournamentMatches(
				selectedPlayers,
				tournament.id
			);

			tournaments = tournaments.map((item) =>
				item.id === tournament.id
					? {
							...item,
							status: 'Completed',
							matches: result.matches,
							rankings: result.rankings
						}
					: item
			);

			if (editingId === tournament.id) {
				clearTournamentForm();
			}

			activeTournamentId = tournament.id;

			showMessage(
				'Tournament completed and match results recorded.'
			);
		} catch (error) {
			showMessage(error.message, 'error');
		}
	}

	function openMatches(tournamentId) {
		activeTournamentId = tournamentId;
	}

	function closeMatches() {
		activeTournamentId = null;
	}

	function deleteTournament(tournamentId) {
		const tournament = tournaments.find(
			(item) => item.id === tournamentId
		);

		if (!tournament) {
			return;
		}

		const shouldDelete = confirm(
			`Delete ${tournament.name}?`
		);

		if (!shouldDelete) {
			return;
		}

		tournaments = tournaments.filter(
			(item) => item.id !== tournamentId
		);

		if (editingId === tournamentId) {
			clearTournamentForm();
		}

		if (activeTournamentId === tournamentId) {
			activeTournamentId = null;
		}

		showMessage('Tournament deleted successfully.');
	}

	function cancelTournamentEdit() {
		clearTournamentForm();
		showMessage('Editing cancelled.');
	}
</script>

<section class="panel">
	<div class="section-heading">
		<div>
			<p class="section-label">Tournament Management</p>
			<h2>Create and manage tournaments</h2>
		</div>

		<span class="player-count">
			{tournaments.length}
			{tournaments.length === 1 ? 'Tournament' : 'Tournaments'}
		</span>
	</div>

	<TournamentForm
		{players}
		bind:tournamentName
		bind:tournamentDate
		bind:selectedPlayerIds
		{editingId}
		{saveTournament}
		{cancelTournamentEdit}
	/>

	{#if message}
		<p class="message" class:error={messageType === 'error'}>
			{message}
		</p>
	{/if}

	<TournamentList
		{tournaments}
		{players}
		{editTournament}
		{deleteTournament}
		{startTournament}
		{openMatches}
	/>

	{#if activeTournament}
		<MatchBoard
			tournament={activeTournament}
			{closeMatches}
		/>
	{/if}
</section>