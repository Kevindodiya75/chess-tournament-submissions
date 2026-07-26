<script lang="ts">
	import { enhance } from '$app/forms';
</script>

<div class="mx-auto max-w-sm px-6 py-24 text-center">
	<p class="text-sm text-slate-500">Sign out of Chess Tournament Manager?</p>
	<form method="POST" use:enhance class="mt-4">
		<button
			type="submit"
			class="rounded-lg bg-slate-900 px-4 py-2 text-sm font-medium text-white hover:bg-slate-800"
		>
			Sign out
		</button>
	</form>
</div>
