<script>
	let {
		name = $bindable(''),
		email = $bindable(''),
		rating = $bindable(''),
		editingId,
		savePlayer,
		cancelEdit
	} = $props();
</script>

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