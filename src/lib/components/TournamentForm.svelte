<script>
	import { createEventDispatcher } from 'svelte';

	export let tournament = null;

	const dispatch = createEventDispatcher();

	let name = tournament?.name ?? '';
	let location = tournament?.location ?? '';
	let startDate = tournament?.startDate ?? '';
	let endDate = tournament?.endDate ?? '';
	let description = tournament?.description ?? '';

	let errors = {};

	function validate() {
		errors = {};

		if (!name.trim()) errors.name = 'Tournament name is required.';
		if (!location.trim()) errors.location = 'Location is required.';
		if (!startDate) errors.startDate = 'Start date is required.';
		if (!endDate) errors.endDate = 'End date is required.';
		if (startDate && endDate && new Date(endDate) < new Date(startDate)) {
			errors.endDate = 'End date cannot be before the start date.';
		}

		return Object.keys(errors).length === 0;
	}

	function handleSubmit() {
		if (!validate()) return;
		dispatch('submit', { name, location, startDate, endDate, description });
	}
</script>

<form class="space-y-4" on:submit|preventDefault={handleSubmit}>
	<div>
		<label class="label" for="tournament-name">Tournament name</label>
		<input id="tournament-name" class="input" bind:value={name} placeholder="Spring Open 2026" />
		{#if errors.name}<p class="mt-1 text-xs text-red-600">{errors.name}</p>{/if}
	</div>

	<div>
		<label class="label" for="tournament-location">Location</label>
		<input id="tournament-location" class="input" bind:value={location} placeholder="Community Hall, Solan" />
		{#if errors.location}<p class="mt-1 text-xs text-red-600">{errors.location}</p>{/if}
	</div>

	<div class="grid grid-cols-2 gap-4">
		<div>
			<label class="label" for="tournament-start">Start date</label>
			<input id="tournament-start" class="input" type="date" bind:value={startDate} />
			{#if errors.startDate}<p class="mt-1 text-xs text-red-600">{errors.startDate}</p>{/if}
		</div>
		<div>
			<label class="label" for="tournament-end">End date</label>
			<input id="tournament-end" class="input" type="date" bind:value={endDate} />
			{#if errors.endDate}<p class="mt-1 text-xs text-red-600">{errors.endDate}</p>{/if}
		</div>
	</div>

	<div>
		<label class="label" for="tournament-description">Description</label>
		<textarea
			id="tournament-description"
			class="input min-h-[80px] resize-y"
			bind:value={description}
			placeholder="Format, time control, prizes..."
		></textarea>
	</div>

	<div class="flex justify-end gap-3 pt-2">
		<button type="button" class="btn-secondary" on:click={() => dispatch('cancel')}>Cancel</button>
		<button type="submit" class="btn-primary">{tournament ? 'Save changes' : 'Create tournament'}</button>
	</div>
</form>
