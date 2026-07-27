<script>
	let players = $state([]);

	let name = $state('');
	let email = $state('');
	let rating = $state('');
	let editingId = $state(null);
	let message = $state('');

	function clearForm() {
		name = '';
		email = '';
		rating = '';
		editingId = null;
	}

	function savePlayer(event) {
		event.preventDefault();

		const cleanName = name.trim();
		const cleanEmail = email.trim();
		const numericRating = Number(rating);

		if (!cleanName || !cleanEmail || numericRating < 1) {
			message = 'Please enter valid player details.';
			return;
		}

		const emailAlreadyExists = players.some(
			(player) =>
				player.email.toLowerCase() === cleanEmail.toLowerCase() &&
				player.id !== editingId
		);

		if (emailAlreadyExists) {
			message = 'A player with this email already exists.';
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
			message = 'Player updated successfully.';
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
		message = 'Player added successfully.';
	}

	function editPlayer(player) {
		name = player.name;
		email = player.email;
		rating = player.rating;
		editingId = player.id;
		message = `Editing ${player.name}`;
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

		message = 'Player deleted successfully.';
	}

	function cancelEdit() {
		clearForm();
		message = 'Editing cancelled.';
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

	<form class="player-form" onsubmit={savePlayer}>
		<div class="form-group">
			<label for="player-name">Player Name</label>
			<input
				id="player-name"
				type="text"
				placeholder="Enter player name"
				bind:value={name}
				required
			/>
		</div>

		<div class="form-group">
			<label for="player-email">Email Address</label>
			<input
				id="player-email"
				type="email"
				placeholder="Enter email address"
				bind:value={email}
				required
			/>
		</div>

		<div class="form-group">
			<label for="player-rating">Chess Rating</label>
			<input
				id="player-rating"
				type="number"
				min="1"
				placeholder="Example: 1200"
				bind:value={rating}
				required
			/>
		</div>

		<div class="form-actions">
			<button class="primary-button" type="submit">
				{editingId === null ? 'Add Player' : 'Update Player'}
			</button>

			{#if editingId !== null}
				<button class="secondary-button" type="button" onclick={cancelEdit}>
					Cancel
				</button>
			{/if}
		</div>
	</form>

	{#if message}
		<p class="message">{message}</p>
	{/if}

	<div class="table-container">
		{#if players.length === 0}
			<div class="empty-state">
				<h3>No players added</h3>
				<p>Add your first chess player using the form above.</p>
			</div>
		{:else}
			<table>
				<thead>
					<tr>
						<th>No.</th>
						<th>Name</th>
						<th>Email</th>
						<th>Rating</th>
						<th>Actions</th>
					</tr>
				</thead>

				<tbody>
					{#each players as player, index (player.id)}
						<tr>
							<td>{index + 1}</td>
							<td class="player-name">{player.name}</td>
							<td>{player.email}</td>
							<td>{player.rating}</td>
							<td>
								<div class="table-actions">
									<button
										class="edit-button"
										type="button"
										onclick={() => editPlayer(player)}
									>
										Edit
									</button>

									<button
										class="delete-button"
										type="button"
										onclick={() => deletePlayer(player.id)}
									>
										Delete
									</button>
								</div>
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
		{/if}
	</div>
</section>