<script lang="ts">
	import { enhance } from '$app/forms';
	import Spinner from '$lib/components/Spinner.svelte';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
	let isSubmitting = $state(false);
</script>

<div class="mx-auto flex min-h-[70vh] max-w-sm items-center px-6">
	<div class="w-full rounded-xl bg-white p-8 shadow-sm">
		<h1 class="text-lg font-semibold text-slate-900">Chess Tournament Manager</h1>
		<p class="mt-1 text-sm text-slate-500">Enter the admin password to continue.</p>

		<form
			method="POST"
			use:enhance={() => {
				isSubmitting = true;
				return async ({ update }) => {
					isSubmitting = false;
					await update();
				};
			}}
			class="mt-6"
		>
			<input type="hidden" name="redirectTo" value={data.redirectTo} />

			<label for="password" class="block text-sm font-medium text-slate-700">Password</label>
			<input
				id="password"
				name="password"
				type="password"
				autocomplete="current-password"
				required
				aria-invalid={form?.error ? 'true' : undefined}
				aria-describedby={form?.error ? 'login-error' : undefined}
				class="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-slate-500 focus:ring-1 focus:ring-slate-500 focus:outline-none"
			/>
			{#if form?.error}
				<p id="login-error" class="mt-2 text-xs text-red-600">{form.error}</p>
			{/if}

			<button
				type="submit"
				disabled={isSubmitting}
				class="mt-4 flex w-full items-center justify-center gap-2 rounded-lg bg-slate-900 px-4 py-2 text-sm font-medium text-white hover:bg-slate-800 disabled:cursor-not-allowed disabled:opacity-70"
			>
				{#if isSubmitting}
					<Spinner class="text-white" />
				{/if}
				Sign in
			</button>
		</form>
	</div>
</div>
