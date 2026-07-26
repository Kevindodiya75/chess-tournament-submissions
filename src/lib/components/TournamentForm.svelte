<script lang="ts">
	type Props = {
		values?: { name?: string; description?: string | null; totalRounds?: number | string };
		errors?: Record<string, string[]>;
		disableTotalRounds?: boolean;
	};

	let { values = {}, errors = {}, disableTotalRounds = false }: Props = $props();
</script>

<div class="space-y-4">
	<div>
		<label for="name" class="block text-sm font-medium text-slate-700">Tournament Name</label>
		<input
			id="name"
			name="name"
			type="text"
			value={values.name ?? ''}
			aria-invalid={errors.name ? 'true' : undefined}
			aria-describedby={errors.name ? 'name-error' : undefined}
			class="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-slate-500 focus:ring-1 focus:ring-slate-500 focus:outline-none"
			placeholder="Spring Club Championship"
		/>
		{#if errors.name}
			<p id="name-error" class="mt-1 text-xs text-red-600">{errors.name[0]}</p>
		{/if}
	</div>

	<div>
		<label for="description" class="block text-sm font-medium text-slate-700">
			Description <span class="text-slate-400">(optional)</span>
		</label>
		<textarea
			id="description"
			name="description"
			rows="2"
			aria-invalid={errors.description ? 'true' : undefined}
			aria-describedby={errors.description ? 'description-error' : undefined}
			class="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-slate-500 focus:ring-1 focus:ring-slate-500 focus:outline-none"
			placeholder="Weekly club tournament, standard time control">{values.description ?? ''}</textarea
		>
		{#if errors.description}
			<p id="description-error" class="mt-1 text-xs text-red-600">{errors.description[0]}</p>
		{/if}
	</div>

	<div>
		<label for="totalRounds" class="block text-sm font-medium text-slate-700">Total Rounds</label>
		<input
			id="totalRounds"
			name="totalRounds"
			type="number"
			value={values.totalRounds ?? ''}
			disabled={disableTotalRounds}
			aria-invalid={errors.totalRounds ? 'true' : undefined}
			aria-describedby={errors.totalRounds
				? 'totalRounds-error'
				: disableTotalRounds
					? 'totalRounds-hint'
					: undefined}
			class="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-slate-500 focus:ring-1 focus:ring-slate-500 focus:outline-none disabled:bg-slate-50 disabled:text-slate-400"
			placeholder="5"
		/>
		{#if disableTotalRounds}
			<p id="totalRounds-hint" class="mt-1 text-xs text-slate-400">
				Set when the tournament was created — can't be changed.
			</p>
		{/if}
		{#if errors.totalRounds}
			<p id="totalRounds-error" class="mt-1 text-xs text-red-600">{errors.totalRounds[0]}</p>
		{/if}
	</div>
</div>
