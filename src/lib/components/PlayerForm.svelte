<script lang="ts">
	type Props = {
		values?: { name?: string; email?: string | null; rating?: number | string };
		errors?: Record<string, string[]>;
	};

	let { values = {}, errors = {} }: Props = $props();
</script>

<div class="space-y-4">
	<div>
		<label for="name" class="block text-sm font-medium text-slate-700">Name</label>
		<input
			id="name"
			name="name"
			type="text"
			value={values.name ?? ''}
			aria-invalid={errors.name ? 'true' : undefined}
			aria-describedby={errors.name ? 'name-error' : undefined}
			class="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-slate-500 focus:ring-1 focus:ring-slate-500 focus:outline-none"
			placeholder="Magnus Carlsen"
		/>
		{#if errors.name}
			<p id="name-error" class="mt-1 text-xs text-red-600">{errors.name[0]}</p>
		{/if}
	</div>

	<div>
		<label for="email" class="block text-sm font-medium text-slate-700">
			Email <span class="text-slate-400">(optional)</span>
		</label>
		<input
			id="email"
			name="email"
			type="email"
			value={values.email ?? ''}
			aria-invalid={errors.email ? 'true' : undefined}
			aria-describedby={errors.email ? 'email-error' : undefined}
			class="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-slate-500 focus:ring-1 focus:ring-slate-500 focus:outline-none"
			placeholder="magnus@example.com"
		/>
		{#if errors.email}
			<p id="email-error" class="mt-1 text-xs text-red-600">{errors.email[0]}</p>
		{/if}
	</div>

	<div>
		<label for="rating" class="block text-sm font-medium text-slate-700">Rating</label>
		<input
			id="rating"
			name="rating"
			type="number"
			value={values.rating ?? ''}
			aria-invalid={errors.rating ? 'true' : undefined}
			aria-describedby={errors.rating ? 'rating-error' : undefined}
			class="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-slate-500 focus:ring-1 focus:ring-slate-500 focus:outline-none"
			placeholder="1500"
		/>
		{#if errors.rating}
			<p id="rating-error" class="mt-1 text-xs text-red-600">{errors.rating[0]}</p>
		{/if}
	</div>
</div>
