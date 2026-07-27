<script>
	import { onMount } from 'svelte';
	import PlayerManager from './components/PlayerManager.svelte';
	import TournamentManager from './components/TournamentManager.svelte';
	import {
		loadApplicationData,
		saveApplicationData
	} from './lib/database.js';

	let players = $state([]);
	let tournaments = $state([]);

	let databaseReady = $state(false);
	let storageMessage = $state('Loading saved data...');
	let storageMessageType = $state('loading');

	onMount(async () => {
		try {
			const savedData = await loadApplicationData();

			players = Array.isArray(savedData.players)
				? savedData.players
				: [];

			tournaments = Array.isArray(savedData.tournaments)
				? savedData.tournaments
				: [];

			storageMessage =
				'Saved data loaded from the browser database.';

			storageMessageType = 'success';
		} catch (error) {
			console.error(
				'Unable to load application data:',
				error
			);

			storageMessage =
				'Browser database unavailable. Data may not remain after refresh.';

			storageMessageType = 'error';
		} finally {
			databaseReady = true;
		}
	});

	$effect(() => {
		const playerSnapshot = $state.snapshot(players);

		const tournamentSnapshot =
			$state.snapshot(tournaments);

		if (!databaseReady) {
			return;
		}

		const saveTimer = setTimeout(() => {
			saveApplicationData(
				playerSnapshot,
				tournamentSnapshot
			)
				.then(() => {
					storageMessage =
						'Changes saved automatically.';

					storageMessageType = 'success';
				})
				.catch((error) => {
					console.error(
						'Unable to save application data:',
						error
					);

					storageMessage =
						'Unable to save changes to the browser database.';

					storageMessageType = 'error';
				});
		}, 300);

		return () => {
			clearTimeout(saveTimer);
		};
	});
</script>

<svelte:head>
	<title>Chess Tournament Manager</title>

	<meta
		name="description"
		content="A simple chess tournament management application"
	/>
</svelte:head>

<main class="page">
	<header class="hero">
		<div class="logo">♞</div>

		<div>
			<p class="application-label">
				Tournament Management System
			</p>

			<h1>Chess Tournament Manager</h1>

			<p class="hero-description">
				Manage players, tournaments, matches and final rankings.
			</p>
		</div>
	</header>

	<p
		class="storage-status"
		class:error={storageMessageType === 'error'}
		class:loading={storageMessageType === 'loading'}
	>
		<span class="storage-dot"></span>
		{storageMessage}
	</p>

	{#if databaseReady}
		<PlayerManager bind:players />

		<TournamentManager
			{players}
			bind:tournaments
		/>
	{:else}
		<section class="panel database-loading">
			<h2>Loading application</h2>
			<p>Please wait while saved data is being loaded.</p>
		</section>
	{/if}
</main>