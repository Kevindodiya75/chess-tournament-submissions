<script lang="ts">
	import { page } from '$app/state';
	import { enhance } from '$app/forms';

	const links = [
		{ href: '/', label: 'Dashboard' },
		{ href: '/players', label: 'Players' },
		{ href: '/tournaments', label: 'Tournaments' }
	];

	function isActive(href: string) {
		return href === '/' ? page.url.pathname === '/' : page.url.pathname.startsWith(href);
	}
</script>

<nav class="border-b border-slate-200 bg-white">
	<div class="mx-auto flex max-w-4xl items-center gap-1 px-6 py-3">
		<span class="mr-4 text-sm font-semibold text-slate-900">Chess Tournament Manager</span>
		{#each links as link (link.href)}
			<a
				href={link.href}
				class="rounded-lg px-3 py-1.5 text-sm font-medium {isActive(link.href)
					? 'bg-slate-100 text-slate-900'
					: 'text-slate-500 hover:text-slate-900'}"
			>
				{link.label}
			</a>
		{/each}
		<form method="POST" action="/logout" use:enhance class="ml-auto">
			<button type="submit" class="rounded-lg px-3 py-1.5 text-sm font-medium text-slate-500 hover:text-slate-900">
				Sign out
			</button>
		</form>
	</div>
</nav>
