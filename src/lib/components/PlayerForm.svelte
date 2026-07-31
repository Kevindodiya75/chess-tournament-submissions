<script>
	import { createEventDispatcher } from 'svelte';
	import { isNameTaken } from '$lib/stores/players.js';

	export let player = null;

	const dispatch = createEventDispatcher();

	let name = player?.name ?? '';
	let age = player?.age ?? '';
	let country = player?.country ?? '';
	let rating = player?.rating ?? 1200;

	let errors = {};

	function validate() {
		errors = {};

		if (!name.trim()) errors.name = 'Name is required.';
		else if (isNameTaken(name, player?.id ?? null)) errors.name = 'A player with this name already exists.';

		if (!age || Number(age) < 5 || Number(age) > 100) errors.age = 'Enter an age between 5 and 100.';
		if (!country.trim()) errors.country = 'Country is required.';
		if (!rating || Number(rating) < 0 || Number(rating) > 3500) errors.rating = 'Enter a rating between 0 and 3500.';

		return Object.keys(errors).length === 0;
	}

	function handleSubmit() {
		if (!validate()) return;
		dispatch('submit', { name, age, country, rating });
	}
</script>

<form class="space-y-4" on:submit|preventDefault={handleSubmit}>
	<div>
		<label class="label" for="player-name">Full name</label>
		<input id="player-name" class="input" bind:value={name} placeholder="Magnus Carlsen" />
		{#if errors.name}<p class="mt-1 text-xs text-red-600">{errors.name}</p>{/if}
	</div>

	<div class="grid grid-cols-2 gap-4">
		<div>
			<label class="label" for="player-age">Age</label>
			<input id="player-age" class="input" type="number" bind:value={age} placeholder="21" />
			{#if errors.age}<p class="mt-1 text-xs text-red-600">{errors.age}</p>{/if}
		</div>
		<div>
			<label class="label" for="player-rating">Rating</label>
			<input id="player-rating" class="input" type="number" bind:value={rating} placeholder="1200" />
			{#if errors.rating}<p class="mt-1 text-xs text-red-600">{errors.rating}</p>{/if}
		</div>
	</div>

	<div>
		<label class="label" for="player-country">Country</label>
		<input id="player-country" class="input" bind:value={country} placeholder="Norway" />
		{#if errors.country}<p class="mt-1 text-xs text-red-600">{errors.country}</p>{/if}
	</div>

	<div class="flex justify-end gap-3 pt-2">
		<button type="button" class="btn-secondary" on:click={() => dispatch('cancel')}>Cancel</button>
		<button type="submit" class="btn-primary">{player ? 'Save changes' : 'Add player'}</button>
	</div>
</form>
