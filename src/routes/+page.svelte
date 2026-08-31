<script>
	import { onMount } from 'svelte';

	let players = $state([]);
	let searchTerm = $state('');
	let showModal = $state(false);
	let editingPlayer = $state(null);

	let currentView = $state('players');

	let tournaments = $state([]);
	let tournamentSearch = $state('');
	let showTournamentModal = $state(false);
	let editingTournament = $state(null);

	let selectedTournamentId = $state('');
	let matchMessage = $state('');

	let tournamentForm = $state({
		name: '',
		date: '',
		description: '',
		playerIds: []
	});

	let form = $state({
		name: '',
		email: '',
		rating: ''
	});

	onMount(() => {
		const savedPlayers = localStorage.getItem('chess-players');

		if (savedPlayers) {
			players = JSON.parse(savedPlayers);
		}

		const savedTournaments = localStorage.getItem('chess-tournaments');

		if (savedTournaments) {
			tournaments = JSON.parse(savedTournaments);
		}
	});

	function savePlayers() {
		localStorage.setItem('chess-players', JSON.stringify(players));
	}

	function saveTournaments() {
		localStorage.setItem('chess-tournaments', JSON.stringify(tournaments));
	}

	function openAddPlayer() {
		editingPlayer = null;

		form = {
			name: '',
			email: '',
			rating: ''
		};

		showModal = true;
	}

	function openEditPlayer(player) {
		editingPlayer = player;

		form = {
			name: player.name,
			email: player.email,
			rating: player.rating
		};

		showModal = true;
	}

	function closeModal() {
		showModal = false;
		editingPlayer = null;
	}

	function savePlayer() {
		if (!form.name.trim() || !form.email.trim()) {
			alert('Please enter the player name and email.');
			return;
		}

		if (editingPlayer) {
			players = players.map((player) =>
				player.id === editingPlayer.id
					? {
							...player,
							name: form.name.trim(),
							email: form.email.trim(),
							rating: form.rating || 'Unrated'
						}
					: player
			);
		} else {
			const newPlayer = {
				id: Date.now(),
				name: form.name.trim(),
				email: form.email.trim(),
				rating: form.rating || 'Unrated'
			};

			players = [...players, newPlayer];
		}

		savePlayers();
		closeModal();
	}

	function deletePlayer(id) {
		const confirmed = confirm('Are you sure you want to delete this player?');

		if (!confirmed) return;

		players = players.filter((player) => player.id !== id);

		tournaments = tournaments.map((tournament) => ({
			...tournament,
			playerIds: tournament.playerIds.filter((playerId) => playerId !== id)
		}));

		savePlayers();
		saveTournaments();
	}

	function openAddTournament() {
		editingTournament = null;

		tournamentForm = {
			name: '',
			date: '',
			description: '',
			playerIds: []
		};

		showTournamentModal = true;
	}

	function openEditTournament(tournament) {
		editingTournament = tournament;

		tournamentForm = {
			name: tournament.name,
			date: tournament.date,
			description: tournament.description || '',
			playerIds: [...tournament.playerIds]
		};

		showTournamentModal = true;
	}

	function closeTournamentModal() {
		showTournamentModal = false;
		editingTournament = null;
	}

	function toggleTournamentPlayer(playerId) {
		if (tournamentForm.playerIds.includes(playerId)) {
			tournamentForm.playerIds = tournamentForm.playerIds.filter((id) => id !== playerId);
		} else {
			tournamentForm.playerIds = [...tournamentForm.playerIds, playerId];
		}
	}

	function saveTournament() {
		if (!tournamentForm.name.trim() || !tournamentForm.date) {
			alert('Please enter a tournament name and date.');
			return;
		}

		if (tournamentForm.playerIds.length < 2) {
			alert('Please select at least 2 players.');
			return;
		}

		if (editingTournament) {
			tournaments = tournaments.map((tournament) =>
				tournament.id === editingTournament.id
					? {
							...tournament,
							name: tournamentForm.name.trim(),
							date: tournamentForm.date,
							description: tournamentForm.description.trim(),
							playerIds: [...tournamentForm.playerIds]
						}
					: tournament
			);
		} else {
			const newTournament = {
				id: Date.now(),
				name: tournamentForm.name.trim(),
				date: tournamentForm.date,
				description: tournamentForm.description.trim(),
				playerIds: [...tournamentForm.playerIds],
				matches: [],
				status: 'Upcoming'
			};

			tournaments = [...tournaments, newTournament];
		}

		saveTournaments();
		closeTournamentModal();
	}

	function deleteTournament(id) {
		const confirmed = confirm('Are you sure you want to delete this tournament?');

		if (!confirmed) return;

		tournaments = tournaments.filter((tournament) => tournament.id !== id);
		saveTournaments();

		if (Number(selectedTournamentId) === id) {
			selectedTournamentId = '';
		}
	}

	function showPlayers() {
		currentView = 'players';
		matchMessage = '';
	}

	function showTournaments() {
		currentView = 'tournaments';
		matchMessage = '';
	}

	function showMatches() {
		currentView = 'matches';
		matchMessage = '';
	}

	function showRankings() {
		currentView = 'rankings';
		matchMessage = '';
	}

	function getPlayer(playerId) {
		return players.find((player) => player.id === playerId);
	}

	function shufflePlayers(playerList) {
		const shuffled = [...playerList];

		for (let i = shuffled.length - 1; i > 0; i -= 1) {
			const randomIndex = Math.floor(Math.random() * (i + 1));

			[shuffled[i], shuffled[randomIndex]] = [shuffled[randomIndex], shuffled[i]];
		}

		return shuffled;
	}

	function generateMatches() {
		const tournament = tournaments.find((item) => item.id === Number(selectedTournamentId));

		if (!tournament) {
			alert('Please select a tournament.');
			return;
		}

		if (tournament.playerIds.length < 2) {
			alert('The tournament needs at least 2 players.');
			return;
		}

		const tournamentPlayers = tournament.playerIds.map((id) => getPlayer(id)).filter(Boolean);

		const shuffledPlayers = shufflePlayers(tournamentPlayers);
		const newMatches = [];

		for (let i = 0; i < shuffledPlayers.length - 1; i += 2) {
			const player1 = shuffledPlayers[i];
			const player2 = shuffledPlayers[i + 1];

			const winner = Math.random() < 0.5 ? player1 : player2;

			newMatches.push({
				id: Date.now() + i,
				player1Id: player1.id,
				player2Id: player2.id,
				winnerId: winner.id,
				result: `${winner.name} wins`,
				playedAt: new Date().toISOString()
			});
		}

		if (shuffledPlayers.length % 2 !== 0) {
			const byePlayer = shuffledPlayers[shuffledPlayers.length - 1];

			newMatches.push({
				id: Date.now() + 999,
				player1Id: byePlayer.id,
				player2Id: null,
				winnerId: byePlayer.id,
				result: `${byePlayer.name} receives a bye`,
				playedAt: new Date().toISOString()
			});
		}

		tournaments = tournaments.map((item) =>
			item.id === tournament.id
				? {
						...item,
						matches: newMatches,
						status: 'Completed'
					}
				: item
		);

		saveTournaments();

		matchMessage = `${newMatches.length} match(es) generated successfully.`;
	}

	let filteredPlayers = $derived(
		players.filter((player) => {
			const search = searchTerm.toLowerCase();

			return (
				player.name.toLowerCase().includes(search) || player.email.toLowerCase().includes(search)
			);
		})
	);

	let filteredTournaments = $derived(
		tournaments.filter((tournament) => {
			const search = tournamentSearch.toLowerCase();

			return (
				tournament.name.toLowerCase().includes(search) ||
				tournament.description.toLowerCase().includes(search)
			);
		})
	);
</script>

<svelte:head>
	<title>Chess Tournament Manager</title>
	<meta name="description" content="Manage chess players and tournaments with ease." />
</svelte:head>

<div class="app">
	<header class="topbar">
		<div class="brand">
			<div class="logo">♟</div>

			<div>
				<h1>Chess Tournament</h1>
				<p>Management System</p>
			</div>
		</div>

		<div class="status">
			<span class="status-dot"></span>
			<span>System Ready</span>
		</div>
	</header>

	<div class="layout">
		<aside class="sidebar">
			<nav>
				<button
					class:active={currentView === 'players'}
					class="nav-item"
					type="button"
					onclick={showPlayers}
				>
					<span>♟</span>
					Players
				</button>

				<button
					class:active={currentView === 'tournaments'}
					class="nav-item"
					type="button"
					onclick={showTournaments}
				>
					<span>🏆</span>
					Tournaments
				</button>

				<button
					class:active={currentView === 'matches'}
					class="nav-item"
					type="button"
					onclick={showMatches}
				>
					<span>⚔</span>
					Matches
				</button>

				<button
					class:active={currentView === 'rankings'}
					class="nav-item"
					type="button"
					onclick={showRankings}
				>
					<span>📊</span>
					Rankings
				</button>
			</nav>

			<div class="sidebar-footer">
				<p>Chess Tournament Manager</p>
				<span>Version 1.0</span>
			</div>
		</aside>

		<main class="content">
			{#if currentView === 'players'}
				<section class="page-header">
					<div>
						<p class="eyebrow">PLAYER MANAGEMENT</p>
						<h2>Players</h2>
						<p class="subtitle">Add, edit and manage tournament participants.</p>
					</div>

					<button class="primary-button" onclick={openAddPlayer}>
						<span>+</span>
						Add Player
					</button>
				</section>

				<section class="stats">
					<div class="stat-card">
						<div class="stat-icon">♟</div>

						<div>
							<p>Total Players</p>
							<strong>{players.length}</strong>
						</div>
					</div>

					<div class="stat-card">
						<div class="stat-icon">🏆</div>

						<div>
							<p>Ready for Tournament</p>
							<strong>{players.length}</strong>
						</div>
					</div>
				</section>

				<section class="players-card">
					<div class="card-header">
						<div>
							<h3>All Players</h3>
							<p>{filteredPlayers.length} player(s) found</p>
						</div>

						<div class="search-box">
							<span>⌕</span>

							<input type="search" placeholder="Search players..." bind:value={searchTerm} />
						</div>
					</div>

					{#if filteredPlayers.length > 0}
						<div class="table-wrapper">
							<table>
								<thead>
									<tr>
										<th>PLAYER</th>
										<th>EMAIL</th>
										<th>RATING</th>
										<th>ACTIONS</th>
									</tr>
								</thead>

								<tbody>
									{#each filteredPlayers as player (player.id)}
										<tr>
											<td>
												<div class="player-info">
													<div class="avatar">
														{player.name.charAt(0).toUpperCase()}
													</div>

													<div>
														<strong>{player.name}</strong>
														<span>Player</span>
													</div>
												</div>
											</td>

											<td>{player.email}</td>

											<td>
												<span class="rating">{player.rating}</span>
											</td>

											<td>
												<div class="actions">
													<button class="edit-button" onclick={() => openEditPlayer(player)}>
														Edit
													</button>

													<button class="delete-button" onclick={() => deletePlayer(player.id)}>
														Delete
													</button>
												</div>
											</td>
										</tr>
									{/each}
								</tbody>
							</table>
						</div>
					{:else}
						<div class="empty-state">
							<div class="empty-icon">♟</div>

							<h3>No players yet</h3>

							<p>Add your first player to start building your tournament.</p>

							<button class="primary-button" onclick={openAddPlayer}>
								<span>+</span>
								Add First Player
							</button>
						</div>
					{/if}
				</section>
			{:else if currentView === 'tournaments'}
				<section class="page-header">
					<div>
						<p class="eyebrow">TOURNAMENT MANAGEMENT</p>
						<h2>Tournaments</h2>
						<p class="subtitle">Create tournaments and select participating players.</p>
					</div>

					<button class="primary-button" onclick={openAddTournament}>
						<span>+</span>
						Add Tournament
					</button>
				</section>

				<section class="stats">
					<div class="stat-card">
						<div class="stat-icon">🏆</div>

						<div>
							<p>Total Tournaments</p>
							<strong>{tournaments.length}</strong>
						</div>
					</div>

					<div class="stat-card">
						<div class="stat-icon">👥</div>

						<div>
							<p>Registered Players</p>
							<strong>{players.length}</strong>
						</div>
					</div>
				</section>

				<section class="players-card">
					<div class="card-header">
						<div>
							<h3>All Tournaments</h3>
							<p>{filteredTournaments.length} tournament(s) found</p>
						</div>

						<div class="search-box">
							<span>⌕</span>

							<input
								type="search"
								placeholder="Search tournaments..."
								bind:value={tournamentSearch}
							/>
						</div>
					</div>

					{#if filteredTournaments.length > 0}
						<div class="table-wrapper">
							<table>
								<thead>
									<tr>
										<th>TOURNAMENT</th>
										<th>DATE</th>
										<th>PLAYERS</th>
										<th>STATUS</th>
										<th>ACTIONS</th>
									</tr>
								</thead>

								<tbody>
									{#each filteredTournaments as tournament (tournament.id)}
										<tr>
											<td>
												<strong>{tournament.name}</strong>

												{#if tournament.description}
													<span class="tournament-description">
														{tournament.description}
													</span>
												{/if}
											</td>

											<td>{tournament.date}</td>

											<td>
												<span class="rating">
													{tournament.playerIds.length} players
												</span>
											</td>

											<td>
												<span class="rating">{tournament.status}</span>
											</td>

											<td>
												<div class="actions">
													<button
														class="edit-button"
														onclick={() => openEditTournament(tournament)}
													>
														Edit
													</button>

													<button
														class="delete-button"
														onclick={() => deleteTournament(tournament.id)}
													>
														Delete
													</button>
												</div>
											</td>
										</tr>
									{/each}
								</tbody>
							</table>
						</div>
					{:else}
						<div class="empty-state">
							<div class="empty-icon">🏆</div>

							<h3>No tournaments yet</h3>

							<p>Create a tournament and add players to get started.</p>

							<button class="primary-button" onclick={openAddTournament}>
								<span>+</span>
								Create Tournament
							</button>
						</div>
					{/if}
				</section>

				{#if showTournamentModal}
					<div
						class="modal-backdrop"
						role="presentation"
						onclick={(event) => {
							if (event.target === event.currentTarget) closeTournamentModal();
						}}
					>
						<div class="modal" role="dialog" aria-modal="true">
							<div class="modal-header">
								<div>
									<p class="eyebrow">
										{editingTournament ? 'EDIT TOURNAMENT' : 'NEW TOURNAMENT'}
									</p>

									<h2>
										{editingTournament ? 'Edit Tournament' : 'Create Tournament'}
									</h2>
								</div>

								<button class="close-button" onclick={closeTournamentModal}>×</button>
							</div>

							<div class="form">
								<label>
									Tournament Name

									<input
										type="text"
										placeholder="e.g. Summer Chess Championship"
										bind:value={tournamentForm.name}
									/>
								</label>

								<label>
									Tournament Date

									<input type="date" bind:value={tournamentForm.date} />
								</label>

								<label>
									Description

									<input
										type="text"
										placeholder="Optional tournament description"
										bind:value={tournamentForm.description}
									/>
								</label>

								<div class="player-selection">
									<p>Select Players</p>

									{#if players.length >= 2}
										<div class="player-options">
											{#each players as player (player.id)}
												<label class="player-option">
													<input
														type="checkbox"
														checked={tournamentForm.playerIds.includes(player.id)}
														onchange={() => toggleTournamentPlayer(player.id)}
													/>

													<span>{player.name}</span>
												</label>
											{/each}
										</div>
									{:else}
										<p class="selection-warning">
											Add at least 2 players before creating a tournament.
										</p>
									{/if}
								</div>

								<div class="form-actions">
									<button class="secondary-button" onclick={closeTournamentModal}> Cancel </button>

									<button class="primary-button" onclick={saveTournament}>
										{editingTournament ? 'Update Tournament' : 'Create Tournament'}
									</button>
								</div>
							</div>
						</div>
					</div>
				{/if}
			{:else if currentView === 'matches'}
				<section class="page-header">
					<div>
						<p class="eyebrow">MATCH SYSTEM</p>
						<h2>Matches</h2>
						<p class="subtitle">Randomly pair tournament players and record match results.</p>
					</div>
				</section>

				<section class="players-card">
					<div class="card-header">
						<div>
							<h3>Generate Matches</h3>
							<p>Select a tournament to create random matches.</p>
						</div>
					</div>

					<div class="match-controls">
						<select bind:value={selectedTournamentId}>
							<option value="">Select a tournament</option>

							{#each tournaments as tournament (tournament.id)}
								<option value={tournament.id}>
									{tournament.name}
								</option>
							{/each}
						</select>

						<button class="primary-button" onclick={generateMatches}>
							⚔ Generate Random Matches
						</button>
					</div>

					{#if matchMessage}
						<div class="success-message">
							{matchMessage}
						</div>
					{/if}
				</section>

				{#if selectedTournamentId}
					{@const selectedTournament = tournaments.find(
						(tournament) => tournament.id === Number(selectedTournamentId)
					)}

					{#if selectedTournament && selectedTournament.matches?.length > 0}
						<section class="players-card matches-card">
							<div class="card-header">
								<div>
									<h3>{selectedTournament.name} — Match Results</h3>
									<p>{selectedTournament.matches.length} match(es)</p>
								</div>
							</div>

							<div class="table-wrapper">
								<table>
									<thead>
										<tr>
											<th>MATCH</th>
											<th>PLAYER 1</th>
											<th>PLAYER 2</th>
											<th>RESULT</th>
										</tr>
									</thead>

									<tbody>
										{#each selectedTournament.matches as match, index (match.id)}
											{@const player1 = getPlayer(match.player1Id)}
											{@const player2 = getPlayer(match.player2Id)}

											<tr>
												<td>
													<strong>Match #{index + 1}</strong>
												</td>

												<td>
													{player1?.name ?? 'Unknown Player'}
												</td>

												<td>
													{player2?.name ?? 'BYE'}
												</td>

												<td>
													<span class="winner-badge">
														{match.result}
													</span>
												</td>
											</tr>
										{/each}
									</tbody>
								</table>
							</div>
						</section>
					{:else if selectedTournament}
						<div class="empty-state">
							<div class="empty-icon">⚔</div>

							<h3>No matches generated</h3>

							<p>Click "Generate Random Matches" to create matches for this tournament.</p>
						</div>
					{/if}
				{/if}
			{:else if currentView === 'rankings'}
				<section class="page-header">
					<div>
						<p class="eyebrow">TOURNAMENT RANKINGS</p>
						<h2>Rankings</h2>
						<p class="subtitle">
							Final rankings will be displayed here after the match system is completed.
						</p>
					</div>
				</section>

				<div class="empty-state">
					<div class="empty-icon">📊</div>

					<h3>Rankings coming next</h3>

					<p>
						Match results are now being recorded. The final 1st, 2nd and 3rd place rankings will be
						added next.
					</p>
				</div>
			{/if}
		</main>
	</div>

	{#if showModal}
		<div
			class="modal-backdrop"
			role="presentation"
			onclick={(event) => {
				if (event.target === event.currentTarget) closeModal();
			}}
		>
			<div class="modal" role="dialog" aria-modal="true">
				<div class="modal-header">
					<div>
						<p class="eyebrow">
							{editingPlayer ? 'EDIT PLAYER' : 'NEW PLAYER'}
						</p>

						<h2>
							{editingPlayer ? 'Edit Player' : 'Add Player'}
						</h2>
					</div>

					<button class="close-button" onclick={closeModal}>×</button>
				</div>

				<div class="form">
					<label>
						Player Name

						<input type="text" placeholder="e.g. Magnus Carlsen" bind:value={form.name} />
					</label>

					<label>
						Email Address

						<input type="email" placeholder="player@example.com" bind:value={form.email} />
					</label>

					<label>
						Chess Rating

						<input type="number" min="0" placeholder="e.g. 1800" bind:value={form.rating} />
					</label>

					<div class="form-actions">
						<button class="secondary-button" onclick={closeModal}> Cancel </button>

						<button class="primary-button" onclick={savePlayer}>
							{editingPlayer ? 'Update Player' : 'Add Player'}
						</button>
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	:global(*) {
		box-sizing: border-box;
	}

	:global(body) {
		margin: 0;
		font-family:
			Inter,
			ui-sans-serif,
			system-ui,
			-apple-system,
			BlinkMacSystemFont,
			'Segoe UI',
			sans-serif;
		background: #f5f7fb;
		color: #182230;
	}

	:global(button),
	:global(input),
	:global(select) {
		font: inherit;
	}

	.app {
		min-height: 100vh;
	}

	.topbar {
		height: 76px;
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0 32px;
		background: #111827;
		color: white;
	}

	.brand {
		display: flex;
		align-items: center;
		gap: 12px;
	}

	.logo {
		width: 42px;
		height: 42px;
		display: grid;
		place-items: center;
		border-radius: 10px;
		background: white;
		color: #111827;
		font-size: 24px;
	}

	.brand h1 {
		margin: 0;
		font-size: 18px;
		font-weight: 700;
	}

	.brand p {
		margin: 2px 0 0;
		color: #9ca3af;
		font-size: 12px;
	}

	.status {
		display: flex;
		align-items: center;
		gap: 8px;
		color: #d1d5db;
		font-size: 13px;
	}

	.status-dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: #22c55e;
	}

	.layout {
		display: flex;
		min-height: calc(100vh - 76px);
	}

	.sidebar {
		width: 230px;
		padding: 24px 14px;
		background: white;
		border-right: 1px solid #e5e7eb;
		display: flex;
		flex-direction: column;
	}

	nav {
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	.nav-item {
		display: flex;
		align-items: center;
		gap: 12px;
		width: 100%;
		padding: 12px 14px;
		border: 0;
		border-radius: 8px;
		background: transparent;
		color: #64748b;
		text-align: left;
		font-size: 14px;
		font-weight: 600;
		cursor: pointer;
	}

	.nav-item:hover {
		background: #f1f5f9;
		color: #182230;
	}

	.nav-item.active {
		background: #eef2ff;
		color: #3730a3;
	}

	.sidebar-footer {
		margin-top: auto;
		padding: 14px;
		color: #94a3b8;
		font-size: 11px;
	}

	.sidebar-footer p {
		margin: 0 0 4px;
		font-weight: 600;
	}

	.sidebar-footer span {
		color: #cbd5e1;
	}

	.content {
		flex: 1;
		width: 100%;
		max-width: 1400px;
		margin: 0 auto;
		padding: 40px;
	}

	.page-header {
		display: flex;
		align-items: flex-end;
		justify-content: space-between;
		gap: 20px;
		margin-bottom: 28px;
	}

	.eyebrow {
		margin: 0 0 7px;
		color: #6366f1;
		font-size: 11px;
		font-weight: 800;
		letter-spacing: 1.4px;
	}

	h2 {
		margin: 0;
		font-size: 30px;
		letter-spacing: -0.8px;
	}

	.subtitle {
		margin: 7px 0 0;
		color: #64748b;
		font-size: 14px;
	}

	.primary-button,
	.secondary-button {
		border: 0;
		border-radius: 8px;
		padding: 11px 17px;
		cursor: pointer;
		font-size: 13px;
		font-weight: 700;
	}

	.primary-button {
		background: #4f46e5;
		color: white;
	}

	.primary-button:hover {
		background: #4338ca;
	}

	.primary-button span {
		margin-right: 5px;
		font-size: 17px;
	}

	.secondary-button {
		background: #f1f5f9;
		color: #475569;
	}

	.stats {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 18px;
		margin-bottom: 22px;
	}

	.stat-card {
		display: flex;
		align-items: center;
		gap: 15px;
		padding: 20px;
		background: white;
		border: 1px solid #e5e7eb;
		border-radius: 10px;
	}

	.stat-icon {
		width: 42px;
		height: 42px;
		display: grid;
		place-items: center;
		border-radius: 9px;
		background: #f1f5f9;
		font-size: 20px;
	}

	.stat-card p {
		margin: 0 0 3px;
		color: #64748b;
		font-size: 12px;
	}

	.stat-card strong {
		font-size: 23px;
	}

	.players-card {
		background: white;
		border: 1px solid #e5e7eb;
		border-radius: 10px;
		overflow: hidden;
	}

	.card-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 20px;
		padding: 22px;
		border-bottom: 1px solid #e5e7eb;
	}

	.card-header h3 {
		margin: 0;
		font-size: 16px;
	}

	.card-header p {
		margin: 4px 0 0;
		color: #94a3b8;
		font-size: 12px;
	}

	.search-box {
		width: 260px;
		display: flex;
		align-items: center;
		gap: 8px;
		padding: 9px 12px;
		border: 1px solid #dbe1ea;
		border-radius: 7px;
	}

	.search-box span {
		color: #94a3b8;
		font-size: 20px;
	}

	.search-box input {
		width: 100%;
		border: 0;
		outline: 0;
		color: #182230;
	}

	.table-wrapper {
		overflow-x: auto;
	}

	table {
		width: 100%;
		border-collapse: collapse;
	}

	th {
		padding: 12px 22px;
		background: #f8fafc;
		color: #64748b;
		font-size: 10px;
		font-weight: 800;
		letter-spacing: 0.8px;
		text-align: left;
	}

	td {
		padding: 15px 22px;
		border-top: 1px solid #eef2f7;
		color: #475569;
		font-size: 13px;
	}

	.player-info {
		display: flex;
		align-items: center;
		gap: 11px;
	}

	.avatar {
		width: 36px;
		height: 36px;
		display: grid;
		place-items: center;
		border-radius: 50%;
		background: #e0e7ff;
		color: #4338ca;
		font-weight: 800;
	}

	.player-info strong {
		display: block;
		color: #1e293b;
		font-size: 13px;
	}

	.player-info span {
		display: block;
		margin-top: 2px;
		color: #94a3b8;
		font-size: 11px;
	}

	.rating {
		display: inline-block;
		padding: 5px 9px;
		border-radius: 5px;
		background: #f1f5f9;
		color: #475569;
		font-size: 11px;
		font-weight: 700;
	}

	.actions {
		display: flex;
		gap: 7px;
	}

	.actions button {
		padding: 6px 10px;
		border-radius: 6px;
		cursor: pointer;
		font-size: 11px;
		font-weight: 700;
	}

	.edit-button {
		border: 1px solid #c7d2fe;
		background: #eef2ff;
		color: #4338ca;
	}

	.delete-button {
		border: 1px solid #fecaca;
		background: #fef2f2;
		color: #dc2626;
	}

	.empty-state {
		padding: 70px 20px;
		text-align: center;
	}

	.empty-icon {
		width: 60px;
		height: 60px;
		display: grid;
		place-items: center;
		margin: 0 auto 15px;
		border-radius: 50%;
		background: #f1f5f9;
		font-size: 27px;
	}

	.empty-state h3 {
		margin: 0 0 7px;
		font-size: 17px;
	}

	.empty-state p {
		margin: 0 auto 20px;
		max-width: 450px;
		color: #64748b;
		font-size: 13px;
	}

	.modal-backdrop {
		position: fixed;
		inset: 0;
		display: grid;
		place-items: center;
		padding: 20px;
		background: rgb(15 23 42 / 55%);
		z-index: 100;
	}

	.modal {
		width: min(480px, 100%);
		background: white;
		border-radius: 12px;
		box-shadow: 0 25px 60px rgb(15 23 42 / 25%);
	}

	.modal-header {
		display: flex;
		align-items: flex-start;
		justify-content: space-between;
		padding: 25px;
		border-bottom: 1px solid #e5e7eb;
	}

	.modal-header h2 {
		font-size: 23px;
	}

	.close-button {
		width: 32px;
		height: 32px;
		border: 0;
		border-radius: 6px;
		background: #f1f5f9;
		color: #64748b;
		cursor: pointer;
		font-size: 22px;
	}

	.form {
		padding: 25px;
	}

	label {
		display: block;
		margin-bottom: 18px;
		color: #334155;
		font-size: 12px;
		font-weight: 700;
	}

	label input {
		width: 100%;
		margin-top: 7px;
		padding: 11px 12px;
		border: 1px solid #dbe1ea;
		border-radius: 7px;
		outline: none;
		color: #182230;
	}

	label input:focus {
		border-color: #6366f1;
		box-shadow: 0 0 0 3px rgb(99 102 241 / 10%);
	}

	.form-actions {
		display: flex;
		justify-content: flex-end;
		gap: 9px;
		margin-top: 25px;
	}

	.tournament-description {
		display: block;
		margin-top: 4px;
		color: #94a3b8;
		font-size: 11px;
	}

	.player-selection {
		margin-top: 4px;
	}

	.player-selection > p {
		margin: 0 0 8px;
		color: #334155;
		font-size: 12px;
		font-weight: 700;
	}

	.player-options {
		max-height: 180px;
		overflow-y: auto;
		padding: 10px;
		border: 1px solid #dbe1ea;
		border-radius: 7px;
	}

	.player-option {
		display: flex;
		align-items: center;
		gap: 9px;
		margin-bottom: 9px;
		font-weight: 500;
		cursor: pointer;
	}

	.player-option:last-child {
		margin-bottom: 0;
	}

	.player-option input {
		width: auto;
		margin: 0;
	}

	.selection-warning {
		margin: 0;
		padding: 10px;
		border-radius: 7px;
		background: #fff7ed;
		color: #c2410c;
		font-size: 12px;
	}

	.match-controls {
		display: flex;
		align-items: center;
		gap: 12px;
		padding: 22px;
	}

	.match-controls select {
		flex: 1;
		max-width: 420px;
		padding: 11px 12px;
		border: 1px solid #dbe1ea;
		border-radius: 7px;
		background: white;
		color: #182230;
		outline: none;
	}

	.match-controls select:focus {
		border-color: #6366f1;
	}

	.success-message {
		margin: 0 22px 22px;
		padding: 12px 14px;
		border-radius: 7px;
		background: #f0fdf4;
		color: #15803d;
		font-size: 13px;
		font-weight: 600;
	}

	.winner-badge {
		display: inline-block;
		padding: 5px 9px;
		border-radius: 5px;
		background: #dcfce7;
		color: #15803d;
		font-size: 11px;
		font-weight: 700;
	}

	.matches-card {
		margin-top: 22px;
	}

	@media (max-width: 800px) {
		.sidebar {
			display: none;
		}

		.content {
			padding: 25px 18px;
		}

		.topbar {
			padding: 0 18px;
		}

		.page-header {
			align-items: flex-start;
			flex-direction: column;
		}

		.stats {
			grid-template-columns: 1fr;
		}

		.card-header {
			align-items: stretch;
			flex-direction: column;
		}

		.search-box {
			width: 100%;
		}

		.match-controls {
			align-items: stretch;
			flex-direction: column;
		}

		.match-controls select {
			max-width: none;
		}
	}
</style>
