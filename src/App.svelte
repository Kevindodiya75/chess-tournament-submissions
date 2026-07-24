<script>
	import { chessSources, chessUpdates } from './lib/chessUpdates.js';

	let activePage = $state('home');

	let playerName = $state('');
	let playerAge = $state('');
	let playerEmail = $state('');
	let playerRating = $state('');
	let playerMessage = $state('');
	let editingPlayerId = $state(null);

	let tournamentName = $state('');
	let tournamentDate = $state('');
	let tournamentLocation = $state('');
	let tournamentMessage = $state('');
	let editingTournamentId = $state(null);

	let players = $state([
    {
        id: 1,
        name: "Abirami",
        age: 21,
        email: "abirami@example.com",
        rating: 1200
    },
    {
        id: 2,
        name: "Divya",
        age: 22,
        email: "divya@example.com",
        rating: 1180
    },
    {
        id: 3,
        name: "Priya",
        age: 20,
        email: "priya@example.com",
        rating: 1160
    },
    {
        id: 4,
        name: "Kavin",
        age: 23,
        email: "kavin@example.com",
        rating: 1210
    },
	{
		id:5,
		name: "Maha",
		age: 24,
		email: "maha@example.com",
		rating: 1190
	}
]);
let tournaments = $state([
	{
		id: 1,
		name: "Tenkasi Chess Championship 2026",
		date: "2026-07-23",
		location: "Tenkasi",
		status: "Draft",
		participantIds: [1, 2, 3, 4, 5],
		matches: [],
		championId: null,
		runnerUpId: null,
		thirdPlaceId: null	
	}
]);

	let selectedTournamentId = $state(null);

	let selectedTournament = $derived(
		tournaments.find((tournament) => tournament.id === selectedTournamentId)
	);

	const pages = [
		{ id: 'home', label: 'Home' },
		{ id: 'updates', label: 'Live Updates' },
		{ id: 'players', label: 'Players' },
		{ id: 'tournaments', label: 'Tournaments' },
		{ id: 'rankings', label: 'Rankings' }
	];

	function changePage(page) {
		activePage = page;
		playerMessage = '';
		tournamentMessage = '';

		if (page !== 'tournaments') {
			selectedTournamentId = null;
		}
	}

	function formatDate(date) {
		return new Date(`${date}T00:00:00`).toLocaleDateString('en-IN', {
			day: 'numeric',
			month: 'short',
			year: 'numeric'
		});
	}

	function resetPlayerForm() {
		playerName = '';
		playerAge = '';
		playerEmail = '';
		playerRating = '';
		editingPlayerId = null;
	}

	function savePlayer() {
		const name = playerName.trim();
		const email = playerEmail.trim().toLowerCase();

		if (!name || !playerAge || !email) {
			playerMessage = 'Please fill in name, age, and email.';
			return;
		}

		const emailAlreadyUsed = players.some(
			(player) => player.email === email && player.id !== editingPlayerId
		);

		if (emailAlreadyUsed) {
			playerMessage = 'A player with this email already exists.';
			return;
		}

		const playerDetails = {
			name,
			age: Number(playerAge),
			email,
			rating: playerRating ? Number(playerRating) : 'Not rated'
		};

		if (editingPlayerId !== null) {
			players = players.map((player) =>
				player.id === editingPlayerId ? { ...player, ...playerDetails } : player
			);
			playerMessage = 'Player updated successfully.';
		} else {
			players.push({
				id: Date.now(),
				...playerDetails
			});
			playerMessage = 'Player added successfully.';
		}

		resetPlayerForm();
	}

	function startPlayerEdit(player) {
		playerName = player.name;
		playerAge = player.age;
		playerEmail = player.email;
		playerRating = player.rating === 'Not rated' ? '' : player.rating;
		editingPlayerId = player.id;
		playerMessage = `Editing ${player.name}.`;
	}

	function cancelPlayerEdit() {
		resetPlayerForm();
		playerMessage = 'Edit cancelled.';
	}

	function deletePlayer(playerId) {
		const playerInTournament = tournaments.some(
			(tournament) =>
				tournament.status !== 'Draft' && tournament.participantIds.includes(playerId)
		);

		if (playerInTournament) {
			playerMessage = 'Cannot delete a player from a completed or active tournament.';
			return;
		}

		players = players.filter((player) => player.id !== playerId);

		tournaments = tournaments.map((tournament) => ({
			...tournament,
			participantIds: tournament.participantIds.filter((id) => id !== playerId)
		}));

		if (editingPlayerId === playerId) {
			resetPlayerForm();
		}

		playerMessage = 'Player deleted successfully.';
	}

	function resetTournamentForm() {
		tournamentName = '';
		tournamentDate = '';
		tournamentLocation = '';
		editingTournamentId = null;
	}

	function saveTournament() {
		const name = tournamentName.trim();
		const location = tournamentLocation.trim();

		if (!name || !tournamentDate || !location) {
			tournamentMessage = 'Please fill in all tournament details.';
			return;
		}

		const tournamentDetails = {
			name,
			date: tournamentDate,
			location
		};

		if (editingTournamentId !== null) {
			tournaments = tournaments.map((tournament) =>
				tournament.id === editingTournamentId
					? { ...tournament, ...tournamentDetails }
					: tournament
			);
			tournamentMessage = 'Tournament updated successfully.';
		} else {
			tournaments.push({
				id: Date.now(),
				...tournamentDetails,
				status: 'Draft',
				participantIds: [],
				matches: []
			});
			tournamentMessage = 'Tournament created successfully.';
		}

		resetTournamentForm();
	}

	function startTournamentEdit(tournament) {
		tournamentName = tournament.name;
		tournamentDate = tournament.date;
		tournamentLocation = tournament.location;
		editingTournamentId = tournament.id;
		tournamentMessage = `Editing ${tournament.name}.`;
	}

	function cancelTournamentEdit() {
		resetTournamentForm();
		tournamentMessage = 'Edit cancelled.';
	}

	function deleteTournament(tournamentId) {
		tournaments = tournaments.filter((tournament) => tournament.id !== tournamentId);

		if (editingTournamentId === tournamentId) {
			resetTournamentForm();
		}

		if (selectedTournamentId === tournamentId) {
			selectedTournamentId = null;
		}

		tournamentMessage = 'Tournament deleted successfully.';
	}

	function openTournamentDetails(tournamentId) {
		selectedTournamentId = tournamentId;
		tournamentMessage = '';
	}

	function closeTournamentDetails() {
		selectedTournamentId = null;
	}

	function toggleTournamentPlayer(playerId) {
		if (!selectedTournament || selectedTournament.status !== 'Draft') {
			tournamentMessage = 'Players can only be changed while the tournament is in Draft status.';
			return;
		}

		const playerIsSelected = selectedTournament.participantIds.includes(playerId);

		tournaments = tournaments.map((tournament) => {
			if (tournament.id !== selectedTournamentId) {
				return tournament;
			}

			return {
				...tournament,
				participantIds: playerIsSelected
					? tournament.participantIds.filter((id) => id !== playerId)
					: [...tournament.participantIds, playerId]
			};
		});
	}

	function shufflePlayerIds(playerIds) {
		const shuffledPlayerIds = [...playerIds];

		for (let currentIndex = shuffledPlayerIds.length - 1; currentIndex > 0; currentIndex -= 1) {
			const randomIndex = Math.floor(Math.random() * (currentIndex + 1));

			[shuffledPlayerIds[currentIndex], shuffledPlayerIds[randomIndex]] = [
				shuffledPlayerIds[randomIndex],
				shuffledPlayerIds[currentIndex]
			];
		}

		return shuffledPlayerIds;
	}

	function createRoundMatches(tournamentId, playerIds, round) {
		const shuffledPlayerIds = shufflePlayerIds(playerIds);
		const matches = [];
		let matchNumber = 1;
		let byePlayerId = null;

		if (shuffledPlayerIds.length % 2 !== 0) {
			byePlayerId = shuffledPlayerIds.pop();
		}

		for (let playerIndex = 0; playerIndex < shuffledPlayerIds.length; playerIndex += 2) {
			matches.push({
				id: `${tournamentId}-round-${round}-match-${matchNumber}`,
				round,
				matchNumber,
				playerOneId: shuffledPlayerIds[playerIndex],
				playerTwoId: shuffledPlayerIds[playerIndex + 1],
				winnerId: null,
				status: 'Pending'
			});

			matchNumber += 1;
		}

		if (byePlayerId !== null) {
			matches.push({
				id: `${tournamentId}-round-${round}-bye-${matchNumber}`,
				round,
				matchNumber,
				playerOneId: byePlayerId,
				playerTwoId: null,
				winnerId: byePlayerId,
				status: 'Completed'
			});
		}

		return matches;
	}

	function generateFirstRound(tournamentId) {
		const tournament = tournaments.find((item) => item.id === tournamentId);

		if (!tournament || tournament.participantIds.length < 2) {
			tournamentMessage = 'Select at least two players before generating matches.';
			return;
		}

		if (tournament.status !== 'Draft') {
			tournamentMessage = 'Matches have already been generated for this tournament.';
			return;
		}

		const matches = createRoundMatches(tournamentId, tournament.participantIds, 1);

		tournaments = tournaments.map((item) =>
			item.id === tournamentId
				? {
						...item,
						status: 'In Progress',
						matches
					}
				: item
		);

		selectedTournamentId = tournamentId;
		tournamentMessage = 'Round 1 matches generated successfully.';
	}

	function getPlayerName(playerId) {
		return players.find((player) => player.id === playerId)?.name ?? 'Unknown player';
	}
    function getThirdPlace(tournament) {
	if (tournament.matches.length < 2) return null;

	const semiFinals = tournament.matches.filter(match => match.round === 1);

	if (semiFinals.length !== 2) return null;

	const losers = semiFinals.map(match =>
		match.winnerId === match.playerOneId
			? match.playerTwoId
			: match.playerOneId
	);
	const thirdPlace = getThirdPlace(tournament);
	


tournaments = tournaments.map(item =>
	item.id === tournamentId
		? {
				...item,
				status: "Completed",
				championId: null,
				runnerUpId: null,
				thirdPlaceId: null
		  }
		: item
);

	if (losers.length !== 2) return null;

	return losers[Math.floor(Math.random() * losers.length)];
}
	function getLatestRoundNumber(tournament) {
		return Math.max(...tournament.matches.map((match) => match.round));
	}

	function getRoundMatches(tournament, roundNumber) {
		return tournament.matches.filter((match) => match.round === roundNumber);
	}

	function getRoundNumbers(tournament) {
		return [...new Set(tournament.matches.map((match) => match.round))].sort(
			(firstRound, secondRound) => firstRound - secondRound
		);
	}

	function areLatestRoundMatchesComplete(tournament) {
		const latestRoundNumber = getLatestRoundNumber(tournament);

		return getRoundMatches(tournament, latestRoundNumber).every(
			(match) => match.status === 'Completed'
		);
	}

	function getLatestRoundWinnerCount(tournament) {
		const latestRoundNumber = getLatestRoundNumber(tournament);

		return getRoundMatches(tournament, latestRoundNumber).filter(
			(match) => match.winnerId !== null
		).length;
	}

	function recordWinner(tournamentId, matchId, winnerId) {
		tournaments = tournaments.map((tournament) => {
			if (tournament.id !== tournamentId) {
				return tournament;
			}

			return {
				...tournament,
				matches: tournament.matches.map((match) =>
					match.id === matchId
						? {
								...match,
								winnerId,
								status: 'Completed'
							}
						: match
				)
			};
		});

		tournamentMessage = 'Match result saved successfully.';
	}

	function generateNextRound(tournamentId) {
		const tournament = tournaments.find((item) => item.id === tournamentId);

		if (!tournament || !areLatestRoundMatchesComplete(tournament)) {
			tournamentMessage = 'Complete every match in the current round first.';
			return;
		}

		const latestRoundNumber = getLatestRoundNumber(tournament);
		const latestRoundMatches = getRoundMatches(tournament, latestRoundNumber);
		const winnerIds = latestRoundMatches
			.map((match) => match.winnerId)
			.filter((winnerId) => winnerId !== null);

		if (winnerIds.length === 1) {

	const finalMatch = latestRoundMatches[0];

	const runnerUp =
		finalMatch.playerOneId === winnerIds[0]
			? finalMatch.playerTwoId
			: finalMatch.playerOneId;

	tournaments = tournaments.map(item =>
		item.id === tournamentId
			? {
					...item,
					status: "Completed",
					championId: winnerIds[0],
					runnerUpId: runnerUp,
					thirdPlaceId: getThirdPlace(item)
			  }
			: item
	);

	tournamentMessage =
		`${getPlayerName(winnerIds[0])} is the tournament champion.`;

	return;
}

		const nextRoundNumber = latestRoundNumber + 1;
		const matches = createRoundMatches(tournamentId, winnerIds, nextRoundNumber);

		tournaments = tournaments.map((item) =>
			item.id === tournamentId
				? {
						...item,
						matches: [...item.matches, ...matches]
					}
				: item
		);

		tournamentMessage = `Round ${nextRoundNumber} matches generated successfully.`;
	}
</script>

<svelte:head>
	<title>Chess Tournament Manager</title>
</svelte:head>

<nav>
	<h2>♟ Chess Tournament</h2>

	<div class="nav-links">
		{#each pages as page}
			<button class:active={activePage === page.id} onclick={() => changePage(page.id)}>
				{page.label}
			</button>
		{/each}
	</div>
</nav>

<main>
	{#if activePage === 'home'}
		<h1>Chess Tournament Management System</h1>
		<p>Manage players, tournaments, match pairings, and chess-event updates.</p>

		<div class="cards">
			<button onclick={() => changePage('updates')}>Live Chess Updates</button>
			<button onclick={() => changePage('players')}>Manage Players</button>
			<button onclick={() => changePage('tournaments')}>Manage Tournaments</button>
			<button onclick={() => changePage('rankings')}>View Rankings</button>
		</div>

	{:else if activePage === 'updates'}
		<h1>Live Chess Updates</h1>
		<p class="updates-intro">Current and upcoming chess events from official sources.</p>

		<div class="updates-grid">
			{#each chessUpdates as update}
				<article class="update-card">
					<div class="update-heading">
						<h2>{update.name}</h2>

						<span
							class="update-status"
							class:current={update.status === 'Current'}
							class:upcoming={update.status === 'Upcoming'}
						>
							{update.status}
						</span>
					</div>

					<p>{update.summary}</p>
					<p><strong>Organiser:</strong> {update.organiser}</p>
					<p><strong>Format:</strong> {update.format}</p>
					<p>
						<strong>Schedule:</strong> {formatDate(update.startDate)}
						{#if update.endDate}
							– {formatDate(update.endDate)}
						{/if}
					</p>
					<p><strong>Last verified:</strong> {formatDate(update.lastUpdated)}</p>

					<a href={update.sourceUrl} target="_blank" rel="noreferrer">
						View official source ↗
					</a>
				</article>
			{/each}
		</div>

		<section class="source-section">
			<h2>Official Chess Sources</h2>

			{#each chessSources as source}
				<a href={source.url} target="_blank" rel="noreferrer">
					{source.name} ↗
				</a>
			{/each}
		</section>

	{:else if activePage === 'players'}
		<h1>Players</h1>

		<form
			onsubmit={(event) => {
				event.preventDefault();
				savePlayer();
			}}
		>
			<input bind:value={playerName} placeholder="Player name" required />
			<input bind:value={playerAge} type="number" min="1" placeholder="Age" required />
			<input bind:value={playerEmail} type="email" placeholder="Email address" required />
			<input bind:value={playerRating} type="number" min="0" placeholder="Rating (optional)" />

			<button type="submit">
				{editingPlayerId !== null ? 'Update Player' : 'Add Player'}
			</button>

			{#if editingPlayerId !== null}
				<button type="button" class="cancel-button" onclick={cancelPlayerEdit}>Cancel</button>
			{/if}
		</form>

		{#if playerMessage}
			<p class="message">{playerMessage}</p>
		{/if}

		{#if players.length > 0}
			<table>
				<thead>
					<tr>
						<th>Name</th>
						<th>Age</th>
						<th>Email</th>
						<th>Rating</th>
						<th>Actions</th>
					</tr>
				</thead>

				<tbody>
					{#each players as player}
						<tr>
							<td>{player.name}</td>
							<td>{player.age}</td>
							<td>{player.email}</td>
							<td>{player.rating}</td>
							<td class="actions">
								<button class="edit-button" onclick={() => startPlayerEdit(player)}>Edit</button>
								<button class="delete-button" onclick={() => deletePlayer(player.id)}>Delete</button>
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
		{:else}
			<p>No players have been added yet.</p>
		{/if}

	{:else if activePage === 'tournaments'}
		<h1>Tournaments</h1>

		<form
			onsubmit={(event) => {
				event.preventDefault();
				saveTournament();
			}}
		>
			<input bind:value={tournamentName} placeholder="Tournament name" required />
			<input bind:value={tournamentDate} type="date" required />
			<input bind:value={tournamentLocation} placeholder="Location" required />

			<button type="submit">
				{editingTournamentId !== null ? 'Update Tournament' : 'Create Tournament'}
			</button>

			{#if editingTournamentId !== null}
				<button type="button" class="cancel-button" onclick={cancelTournamentEdit}>Cancel</button>
			{/if}
		</form>

		{#if tournamentMessage}
			<p class="message">{tournamentMessage}</p>
		{/if}

		{#if tournaments.length > 0}
			<table>
				<thead>
					<tr>
						<th>Name</th>
						<th>Date</th>
						<th>Location</th>
						<th>Status</th>
						<th>Players</th>
						<th>Actions</th>
					</tr>
				</thead>

				<tbody>
					{#each tournaments as tournament}
						<tr>
							<td>{tournament.name}</td>
							<td>{formatDate(tournament.date)}</td>
							<td>{tournament.location}</td>
							<td><span class="status">{tournament.status}</span></td>
							<td>{tournament.participantIds.length}</td>
							<td class="actions">
								<button class="manage-button" onclick={() => openTournamentDetails(tournament.id)}>
									Players
								</button>

								{#if tournament.status === 'Draft'}
									<button
										class="generate-button"
										disabled={tournament.participantIds.length < 2}
										onclick={() => generateFirstRound(tournament.id)}
									>
										Generate Matches
									</button>
								{:else}
									<button class="view-button" onclick={() => openTournamentDetails(tournament.id)}>
										View Matches
									</button>
								{/if}

								<button class="edit-button" onclick={() => startTournamentEdit(tournament)}>
									Edit
								</button>
								<button class="delete-button" onclick={() => deleteTournament(tournament.id)}>
									Delete
								</button>
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
		{:else}
			<p>No tournaments have been created yet.</p>
		{/if}

		{#if selectedTournament}
			<section class="participant-panel">
				<div class="participant-header">
					<div>
						<h2>{selectedTournament.name}</h2>

						{#if selectedTournament.status === 'Draft'}
							<p>Select at least two players, then generate Round 1 matches.</p>
						{:else}
							<p>Players are locked because this tournament is in progress.</p>
						{/if}
					</div>

					<button class="cancel-button" onclick={closeTournamentDetails}>Close</button>
				</div>

				{#if players.length > 0}
					<div class="participant-list">
						{#each players as player}
							<label
								class="participant-option"
								class:selected={selectedTournament.participantIds.includes(player.id)}
							>
								<input
									type="checkbox"
									checked={selectedTournament.participantIds.includes(player.id)}
									disabled={selectedTournament.status !== 'Draft'}
									onchange={() => toggleTournamentPlayer(player.id)}
								/>

								<span>
									<strong>{player.name}</strong>
									<small>{player.email}</small>
								</span>
							</label>
						{/each}
					</div>

					<p class="participant-count">
						Selected players: {selectedTournament.participantIds.length}
					</p>
				{:else}
					<p>Add players first, then select tournament participants.</p>
				{/if}

				{#if selectedTournament.matches.length > 0}
					<section class="match-section">
						{#each getRoundNumbers(selectedTournament) as roundNumber}
							<div class="round-section">
								<h3>Round {roundNumber}</h3>

								<div class="match-grid">
									{#each getRoundMatches(selectedTournament, roundNumber) as match}
										<article class="match-card" class:completed={match.status === 'Completed'}>
											<span>Match {match.matchNumber}</span>

											{#if match.playerTwoId !== null}
												<p>
													<strong>{getPlayerName(match.playerOneId)}</strong>
													vs
													<strong>{getPlayerName(match.playerTwoId)}</strong>
												</p>

												{#if match.status === 'Completed'}
													<small class="winner-label">
														Winner: {getPlayerName(match.winnerId)}
													</small>
												{:else}
													<div class="winner-actions">
														<button
															class="winner-button"
															onclick={() =>
																recordWinner(
																	selectedTournament.id,
																	match.id,
																	match.playerOneId
																)}
														>
															{getPlayerName(match.playerOneId)} Won
														</button>

														<button
															class="winner-button"
															onclick={() =>
																recordWinner(
																	selectedTournament.id,
																	match.id,
																	match.playerTwoId
																)}
														>
															{getPlayerName(match.playerTwoId)} Won
														</button>
													</div>
												{/if}
											{:else}
												<p>
													<strong>{getPlayerName(match.playerOneId)}</strong>
													receives a bye.
												</p>
												<small class="winner-label">Automatically advances</small>
											{/if}
										</article>
									{/each}
								</div>
							</div>
						{/each}

						{#if selectedTournament.status === 'In Progress' && areLatestRoundMatchesComplete(selectedTournament)}
							<div class="round-action">
								<button
									class="next-round-button"
									onclick={() => generateNextRound(selectedTournament.id)}
								>
									{#if getLatestRoundWinnerCount(selectedTournament) === 1}
										Complete Tournament
									{:else}
										Generate Round {getLatestRoundNumber(selectedTournament) + 1}
									{/if}
								</button>
							</div>
						{/if}

						{#if selectedTournament.status === 'Completed'}
							<p class="champion-message">
								🏆 Champion: {getPlayerName(selectedTournament.championId)}
							</p>
						{/if}
					</section>
				{/if}
			</section>
		{/if}

	{:else if activePage === 'rankings'}

       <h1>Tournament Rankings</h1>
          {#each tournaments.filter(t=>t.status==="Completed") as tournament}
             <section class="ranking-card">
                 <h2>{tournament.name}</h2>
<p>{formatDate(tournament.date)} · {tournament.location}</p>

<p>🥇 Champion :
<strong>{getPlayerName(tournament.championId)}</strong></p>

<p>🥈 Runner-up :
<strong>{getPlayerName(tournament.runnerUpId)}</strong></p>

<p>🥉 Third Place :
<strong>{getPlayerName(tournament.thirdPlaceId)}</strong></p>

</section>

{:else}

<p>No completed tournaments found.</p>
{/each}
{/if}
</main>