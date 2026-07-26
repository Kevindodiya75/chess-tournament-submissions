<script lang="ts">
	import { page } from '$app/state';
</script>

<div class="mx-auto max-w-md px-6 py-24 text-center">
	<p class="text-sm font-medium text-slate-400">Error {page.status}</p>
	<h1 class="mt-2 text-xl font-semibold text-slate-900">
		{page.error?.message ?? 'Something went wrong'}
	</h1>
	<p class="mt-2 text-sm text-slate-500">
		{page.status === 404
			? "The page you're looking for doesn't exist, or may have been deleted."
			: 'An unexpected error occurred. Try going back to the dashboard.'}
	</p>
	<a
		href="/"
		class="mt-6 inline-block rounded-lg bg-slate-900 px-4 py-2 text-sm font-medium text-white hover:bg-slate-800"
	>
		Back to Dashboard
	</a>
</div>
