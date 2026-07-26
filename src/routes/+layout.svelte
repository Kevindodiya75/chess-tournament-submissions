<script lang="ts">
	import '../app.css';
	import favicon from '$lib/assets/favicon.svg';
	import ToastContainer from '$lib/components/ToastContainer.svelte';
	import Nav from '$lib/components/Nav.svelte';
	import NavigationProgress from '$lib/components/NavigationProgress.svelte';
	import { page } from '$app/state';

	let { children } = $props();

	const isLoginPage = $derived(page.url.pathname === '/login');
</script>

<svelte:head>
	<link rel="icon" href={favicon} />
</svelte:head>

<NavigationProgress />
<ToastContainer />
{#if !isLoginPage}
	<Nav />
{/if}
{@render children()}
