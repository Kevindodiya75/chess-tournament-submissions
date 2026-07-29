<script>
	import { onMount } from 'svelte';
	import TournamentForm from '$lib/TournamentForm.svelte';
	import TournamentTable from '$lib/TournamentTable.svelte';
	import { loadPlayers } from '$lib/playerStorage';
	import { loadTournaments, saveTournaments, generateTournamentId } from '$lib/tournamentStorage';

	let players = $state([]);
	let tournaments = $state([]);
	let editingTournament = $state(null);
	let showForm = $state(false);

	onMount(() => {
		players = loadPlayers();
		tournaments = loadTournaments();
	});

	function openCreateForm() {
		editingTournament = { id: '', name: '', date: '', location: '', registeredPlayers: [] };
		showForm = true;
	}

	function openEditForm(tournament) {
		editingTournament = { ...tournament };
		showForm = true;
	}

	function closeForm() {
		showForm = false;
		editingTournament = null;
	}

	function saveTournament(record) {
		const normalized = {
			id: record.id || generateTournamentId(),
			name: record.name.trim(),
			date: record.date,
			location: record.location.trim(),
			registeredPlayers: record.registeredPlayers ?? []
		};

		if (tournaments.some((item) => item.id === normalized.id)) {
			tournaments = tournaments.map((item) => (item.id === normalized.id ? normalized : item));
		} else {
			tournaments = [normalized, ...tournaments];
		}

		saveTournaments(tournaments);
		closeForm();
	}

	function deleteTournament(id) {
		tournaments = tournaments.filter((item) => item.id !== id);
		saveTournaments(tournaments);
	}

	function registerPlayer(tournament, playerId) {
		if (!players.length) {
			return alert('Add players first before registering them for a tournament.');
		}

		const availablePlayers = players.filter((player) => !tournament.registeredPlayers.includes(player.id));
		if (availablePlayers.length === 0) {
			return alert('All available players are already registered for this tournament.');
		}

		const normalizedId = playerId?.trim();
		if (!normalizedId) {
			return alert('Select a player before clicking Add player.');
		}

		const selectedPlayer = availablePlayers.find((player) => player.id === normalizedId);
		if (!selectedPlayer) {
			return alert('Selected player is not available for this tournament.');
		}

		const updated = { ...tournament };
		updated.registeredPlayers = [...updated.registeredPlayers, normalizedId];
		tournaments = tournaments.map((item) => (item.id === updated.id ? updated : item));
		saveTournaments(tournaments);
	}
</script>

<section class="page-shell">
	<header>
		<div>
			<h1>Tournaments</h1>
			<p>Create tournaments, register players, and manage event details.</p>
		</div>

		<button class="primary-action" onclick={openCreateForm}>Add tournament</button>
	</header>

	{#if showForm}
		<TournamentForm tournament={editingTournament} onSave={saveTournament} onCancel={closeForm} />
	{/if}

	<TournamentTable {tournaments} {players} onEdit={openEditForm} onDelete={deleteTournament} onRegister={registerPlayer} />
</section>

<style>
	.page-shell {
		display: grid;
		gap: 1.5rem;
	}

	header {
		display: flex;
		flex-wrap: wrap;
		justify-content: space-between;
		gap: 1rem;
		align-items: center;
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
