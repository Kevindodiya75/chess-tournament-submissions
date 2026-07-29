<script>
	import { onMount } from 'svelte';
	import PlayerForm from '$lib/PlayerForm.svelte';
	import PlayerTable from '$lib/PlayerTable.svelte';
	import { loadPlayers, savePlayers, generatePlayerId } from '$lib/playerStorage';

	let players = $state([]);
	let editingPlayer = $state(null);
	let showForm = $state(false);

	onMount(() => {
		players = loadPlayers();
	});

	function openCreateForm() {
		editingPlayer = { id: '', name: '', age: '', rating: '', country: '' };
		showForm = true;
	}

	function openEditForm(player) {
		editingPlayer = { ...player };
		showForm = true;
	}

	function closeForm() {
		showForm = false;
		editingPlayer = null;
	}

	function savePlayer(record) {
		const normalized = {
			id: record.id || generatePlayerId(),
			name: record.name.trim(),
			age: Number(record.age),
			rating: Number(record.rating),
			country: record.country.trim()
		};

		if (players.some((player) => player.id === normalized.id)) {
			players = players.map((player) => (player.id === normalized.id ? normalized : player));
		} else {
			players = [normalized, ...players];
		}

		savePlayers(players);
		closeForm();
	}

	function deletePlayer(id) {
		players = players.filter((player) => player.id !== id);
		savePlayers(players);
	}
</script>

<section class="page-shell">
	<header>
		<div>
			<h1>Players</h1>
			<p>Manage chess players: add, edit, and remove player entries.</p>
		</div>

		<button class="primary-action" onclick={openCreateForm}>Add player</button>
	</header>

	{#if showForm}
		<PlayerForm player={editingPlayer} onSave={savePlayer} onCancel={closeForm} />
	{/if}

	<PlayerTable {players} onEdit={openEditForm} onDelete={deletePlayer} />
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
