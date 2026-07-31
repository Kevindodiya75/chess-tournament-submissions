<script>
	import { page } from '$app/stores';

	export let open = false;
	export let onNavigate = () => {};

	const links = [
		{ href: '/', label: 'Dashboard', icon: '◆' },
		{ href: '/players', label: 'Players', icon: '♟' },
		{ href: '/tournaments', label: 'Tournaments', icon: '♜' },
		{ href: '/matches', label: 'Matches', icon: '♞' },
		{ href: '/rankings', label: 'Rankings', icon: '♛' }
	];

	$: currentPath = $page.url.pathname;
</script>

{#if open}
	<div class="fixed inset-0 z-40 bg-ink-900/50 lg:hidden" on:click={onNavigate} role="presentation"></div>
{/if}

<aside
	class="fixed inset-y-0 left-0 z-40 flex w-64 flex-col bg-ink-900 text-ivory-100 transition-transform duration-200 lg:static lg:translate-x-0 {open
		? 'translate-x-0'
		: '-translate-x-full'}"
>
	<div class="flex h-16 items-center gap-2 px-6">
		<span class="text-xl">♞</span>
		<span class="font-display text-lg font-semibold tracking-tight">Rook &amp; Ranks</span>
	</div>
	<div class="checker-rule mx-6"></div>

	<nav class="flex-1 space-y-1 px-3 py-6">
		{#each links as link}
			<a
				href={link.href}
				on:click={onNavigate}
				class="flex items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-medium transition-colors {currentPath === link.href
					? 'bg-felt-700 text-ivory-50'
					: 'text-ivory-200/80 hover:bg-ivory-50/5 hover:text-ivory-50'}"
			>
				<span class="w-4 text-center text-base">{link.icon}</span>
				{link.label}
			</a>
		{/each}
	</nav>

	<div class="px-6 py-5 text-xs text-ivory-200/40">Chess Tournament Manager</div>
</aside>
