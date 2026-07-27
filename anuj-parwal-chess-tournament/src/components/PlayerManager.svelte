<script>
	import PlayerForm from './PlayerForm.svelte';
	import PlayerList from './PlayerList.svelte';

	let { players = $bindable([]) } = $props();

	let name = $state('');
	let email = $state('');
	let rating = $state('');
	let editingId = $state(null);
	let message = $state('');
	let messageType = $state('success');

	function clearForm() {
		name = '';
		email = '';
		rating = '';
		editingId = null;
	}

	function showMessage(text, type = 'success') {
		message = text;
		messageType = type;
	}

	function savePlayer(event) {
		event.preventDefault();

		const cleanName = name.trim();
		const cleanEmail = email.trim();
		const numericRating = Number(rating);

		if (!cleanName || !cleanEmail || numericRating < 1) {
			showMessage('Please enter valid player details.', 'error');
			return;
		}

		const emailAlreadyExists = players.some(
			(player) =>
				player.email.toLowerCase() === cleanEmail.toLowerCase() &&
				player.id !== editingId
		);

		if (emailAlreadyExists) {
			showMessage('A player with this email already exists.', 'error');
			return;
		}

		if (editingId !== null) {
			players = players.map((player) =>
				player.id === editingId
					? {
							...player,
							name: cleanName,
							email: cleanEmail,
							rating: numericRating
						}
					: player
			);

			clearForm();
			showMessage('Player updated successfully.');
			return;
		}

		const newPlayer = {
			id: Date.now(),
			name: cleanName,
			email: cleanEmail,
			rating: numericRating
		};

		players = [...players, newPlayer];

		clearForm();
		showMessage('Player added successfully.');
	}

	function editPlayer(player) {
		name = player.name;
		email = player.email;
		rating = player.rating;
		editingId = player.id;

		showMessage(`Editing ${player.name}`);
	}

	function deletePlayer(playerId) {
		const player = players.find((item) => item.id === playerId);

		if (!player) {
			return;
		}

		const shouldDelete = confirm(`Delete ${player.name}?`);

		if (!shouldDelete) {
			return;
		}

		players = players.filter((item) => item.id !== playerId);

		if (editingId === playerId) {
			clearForm();
		}

		showMessage('Player deleted successfully.');
	}

	function cancelEdit() {
		clearForm();
		showMessage('Editing cancelled.');
	}
</script>

<section class="panel">
	<div class="section-heading">
		<div>
			<p class="section-label">Player Management</p>
			<h2>Add and manage chess players</h2>
		</div>

		<span class="player-count">
			{players.length} {players.length === 1 ? 'Player' : 'Players'}
		</span>
	</div>

	<PlayerForm
		bind:name
		bind:email
		bind:rating
		{editingId}
		{savePlayer}
		{cancelEdit}
	/>

	{#if message}
		<p class="message" class:error={messageType === 'error'}>
			{message}
		</p>
	{/if}

	<PlayerList {players} {editPlayer} {deletePlayer} />
</section>