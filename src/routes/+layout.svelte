<script>
	import '../app.css';
	import Sidebar from '$lib/components/Sidebar.svelte';
	import Navbar from '$lib/components/Navbar.svelte';

	let sidebarOpen = false;
</script>

<div class="flex min-h-full">
	<Sidebar open={sidebarOpen} onNavigate={() => (sidebarOpen = false)} />

	<div class="flex min-h-full flex-1 flex-col lg:pl-0">
		<Navbar onMenuClick={() => (sidebarOpen = !sidebarOpen)} />
		<main class="flex-1 px-4 py-6 sm:px-6 lg:px-8">
			<slot />
		</main>
	</div>
</div>
