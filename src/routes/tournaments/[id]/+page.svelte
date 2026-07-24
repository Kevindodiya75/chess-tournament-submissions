<script>
	import { page } from '$app/stores';
	import { tournaments } from '$lib/stores/tournaments.js';
	import { players } from '$lib/stores/players.js';
	import { matches } from '$lib/stores/matches.js';
	import { generatePairings, randomWinner } from '$lib/utils/pairing.js';
	import { calculateRankings, getPodium } from '$lib/utils/ranking.js';
	import Badge from '$lib/components/common/Badge.svelte';
	import Button from '$lib/components/common/Button.svelte';
	import EmptyState from '$lib/components/common/EmptyState.svelte';

	const tid = $page.params.id;

	let tournament    = $derived($tournaments.find(t => t.id === tid));
	let enrolled      = $derived($players.filter(p => tournament?.playerIds.includes(p.id)));
	let available     = $derived($players.filter(p => !tournament?.playerIds.includes(p.id)));
	let tMatches      = $derived($matches.filter(m => m.tournamentId === tid));
	let currentRound  = $derived(tMatches.length ? Math.max(...tMatches.map(m => m.round)) : 0);
	let roundMatches  = $derived(tMatches.filter(m => m.round === currentRound));
	let roundDone     = $derived(roundMatches.length > 0 && roundMatches.every(m => m.winnerId));
	let rankings      = $derived(tournament ? calculateRankings(tournament.playerIds, tMatches) : []);
	let podium        = $derived(getPodium(rankings));

	let tab = $state('matches');
	let selectedPlayer = $state('');

	// group history by round for display
	let history = $derived(
		tMatches.reduce((acc, m) => {
			(acc[m.round] ??= []).push(m);
			return acc;
		}, {})
	);

	function addPlayer() {
		if (!selectedPlayer) return;
		tournaments.addPlayer(tid, selectedPlayer);
		selectedPlayer = '';
	}

	function kickPlayer(pid) {
		const p = $players.find(x => x.id === pid);
		if (confirm(`Remove ${p?.name} from this tournament?`)) {
			tournaments.removePlayer(tid, pid);
		}
	}

	function start() {
		if (enrolled.length < 2) return alert('Need at least 2 players to start.');
		tournaments.setStatus(tid, 'active');
		nextRound();
	}

	function nextRound() {
		const { pairs, bye } = generatePairings(tournament.playerIds);
		matches.addRound(tid, currentRound + 1, pairs);
		if (bye) {
			const p = $players.find(x => x.id === bye);
			alert(`${p?.name ?? 'A player'} gets a bye this round (odd number of players).`);
		}
	}

	function pickWinner(mid, p1, p2) {
		matches.setWinner(mid, randomWinner(p1, p2));
	}

	function randomiseAll() {
		roundMatches.filter(m => !m.winnerId).forEach(m => {
			matches.setWinner(m.id, randomWinner(m.player1Id, m.player2Id));
		});
	}

	function finish() {
		if (!roundDone) return alert('Finish all matches in the current round first.');
		tournaments.setStatus(tid, 'completed');
		tab = 'rankings';
	}

	const pname = (id) => $players.find(p => p.id === id)?.name ?? 'Unknown';
</script>

<svelte:head><title>{tournament?.name ?? 'Tournament'}</title></svelte:head>

{#if !tournament}
	<EmptyState icon="❓" message="Tournament not found." />
{:else}
	<div class="page">

		<div class="top">
			<div class="top-left">
				<a href="/tournaments" class="back">← Back</a>
				<div class="title-row">
					<h1>{tournament.name}</h1>
					<Badge status={tournament.status} />
				</div>
			</div>

			<div class="top-actions">
				{#if tournament.status === 'pending'}
					<Button onclick={start} disabled={enrolled.length < 2}>▶ Start</Button>
				{:else if tournament.status === 'active'}
					{#if roundDone}
						<Button variant="ghost" onclick={nextRound}>⟳ Next Round</Button>
						<Button onclick={finish}>✓ Finish Tournament</Button>
					{/if}
				{/if}
			</div>
		</div>

		<div class="layout">

			<!-- sidebar: enrolled players -->
			<aside class="sidebar">
				<p class="sidebar-title">Players ({enrolled.length})</p>

				{#if tournament.status === 'pending' && available.length > 0}
					<div class="add-row">
						<select bind:value={selectedPlayer}>
							<option value="">Add player...</option>
							{#each available as p (p.id)}
								<option value={p.id}>{p.name}</option>
							{/each}
						</select>
						<Button onclick={addPlayer} disabled={!selectedPlayer}>Add</Button>
					</div>
				{/if}

				{#if enrolled.length === 0}
					<p class="dim">No players enrolled yet.</p>
				{:else}
					<ul>
						{#each enrolled as p (p.id)}
							<li>
								<span>♟ {p.name} <small>{p.rating}</small></span>
								{#if tournament.status === 'pending'}
									<button class="kick" onclick={() => kickPlayer(p.id)}>✕</button>
								{/if}
							</li>
						{/each}
					</ul>
				{/if}
			</aside>

			<!-- main panel with tabs -->
			<div class="panel">
				<div class="tabs">
					<button class:on={tab === 'matches'} onclick={() => tab = 'matches'}>⚔️ Round</button>
					<button class:on={tab === 'history'} onclick={() => tab = 'history'}>📜 History</button>
					<button class:on={tab === 'rankings'} onclick={() => tab = 'rankings'}>🏅 Rankings</button>
				</div>

				<div class="tab-body">

					{#if tab === 'matches'}
						{#if tournament.status === 'pending'}
							<EmptyState icon="⏳" message="Start the tournament to generate pairings." />
						{:else if roundMatches.length === 0}
							<EmptyState icon="🎲" message="No matches yet for this round." />
						{:else}
							<div class="round-hdr">
								<strong>Round {currentRound}</strong>
								{#if !roundDone}
									<Button variant="ghost" onclick={randomiseAll}>🎲 Randomise All</Button>
								{/if}
							</div>

							<div class="matches">
								{#each roundMatches as m (m.id)}
									<div class="match" class:done={m.winnerId}>
										<div class="players">
											<span class:w={m.winnerId === m.player1Id}>{pname(m.player1Id)}</span>
											<span class="vs">vs</span>
											<span class:w={m.winnerId === m.player2Id}>{pname(m.player2Id)}</span>
										</div>
										{#if m.winnerId}
											<span class="result">🏆 {pname(m.winnerId)}</span>
										{:else}
											<Button variant="ghost" onclick={() => pickWinner(m.id, m.player1Id, m.player2Id)}>
												🎲 Pick
											</Button>
										{/if}
									</div>
								{/each}
							</div>

							{#if roundDone}
								<p class="done-msg">
									✅ Round {currentRound} complete —
									{tournament.status === 'active' ? 'start next round or finish tournament.' : ''}
								</p>
							{/if}
						{/if}

					{:else if tab === 'history'}
						{#if tMatches.length === 0}
							<EmptyState icon="📜" message="No matches played yet." />
						{:else}
							{#each Object.entries(history).reverse() as [round, rMatches]}
								<div class="h-round">
									<p class="h-label">Round {round}</p>
									{#each rMatches as m (m.id)}
										<div class="h-row">
											<span class:w={m.winnerId === m.player1Id}>{pname(m.player1Id)}</span>
											<span class="vs">vs</span>
											<span class:w={m.winnerId === m.player2Id}>{pname(m.player2Id)}</span>
											{#if m.winnerId}
												<span class="h-winner">→ {pname(m.winnerId)}</span>
											{:else}
												<span class="dim">pending</span>
											{/if}
										</div>
									{/each}
								</div>
							{/each}
						{/if}

					{:else if tab === 'rankings'}
						{#if rankings.length === 0}
							<EmptyState icon="🏅" message="No results yet." />
						{:else}
							{#if tournament.status === 'completed'}
								<div class="podium">
									{#each [['gold','🥇'], ['silver','🥈'], ['bronze','🥉']] as [place, medal]}
										{#if podium[place]}
											<div class="podium-card {place}">
												<span>{medal}</span>
												<strong>{pname(podium[place].playerId)}</strong>
												<small>{podium[place].wins} wins</small>
											</div>
										{/if}
									{/each}
								</div>
							{/if}

							<table>
								<thead>
									<tr>
										<th>Rank</th>
										<th>Player</th>
										<th>W</th>
										<th>L</th>
									</tr>
								</thead>
								<tbody>
									{#each rankings as r, i (r.playerId)}
										<tr class:top={i < 3}>
											<td>
												{#if i === 0}🥇{:else if i === 1}🥈{:else if i === 2}🥉{:else}{i+1}{/if}
											</td>
											<td>{pname(r.playerId)}</td>
											<td>{r.wins}</td>
											<td>{r.losses}</td>
										</tr>
									{/each}
								</tbody>
							</table>
						{/if}
					{/if}

				</div>
			</div>
		</div>
	</div>
{/if}

<style>
	.page { display: flex; flex-direction: column; gap: 20px; }

	.top {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		flex-wrap: wrap;
		gap: 12px;
	}

	.back { font-size: 0.85rem; color: #6b7280; text-decoration: none; }
	.back:hover { color: #111; }

	.title-row {
		display: flex;
		align-items: center;
		gap: 10px;
		flex-wrap: wrap;
		margin-top: 4px;
	}

	.title-row h1 { font-size: 1.5rem; margin: 0; }

	.top-actions { display: flex; gap: 8px; align-items: center; }

	.layout {
		display: grid;
		grid-template-columns: 220px 1fr;
		gap: 16px;
		align-items: start;
	}

	@media (max-width: 640px) { .layout { grid-template-columns: 1fr; } }

	/* sidebar */
	.sidebar {
		background: #fff;
		border: 1px solid #e5e7eb;
		border-radius: 10px;
		padding: 14px;
	}

	.sidebar-title {
		font-size: 0.85rem;
		font-weight: 600;
		color: #374151;
		margin: 0 0 10px;
	}

	.add-row {
		display: flex;
		gap: 6px;
		margin-bottom: 10px;
	}

	.add-row select {
		flex: 1;
		padding: 6px 8px;
		border: 1px solid #d1d5db;
		border-radius: 6px;
		font-size: 0.83rem;
		min-width: 0;
	}

	.sidebar ul {
		list-style: none;
		padding: 0;
		margin: 0;
		display: flex;
		flex-direction: column;
		gap: 5px;
	}

	.sidebar li {
		display: flex;
		align-items: center;
		justify-content: space-between;
		background: #f9fafb;
		padding: 6px 8px;
		border-radius: 6px;
		font-size: 0.85rem;
	}

	.sidebar li small { color: #9ca3af; margin-left: 4px; }

	.kick {
		background: none;
		border: none;
		cursor: pointer;
		color: #9ca3af;
		font-size: 0.78rem;
		padding: 1px 4px;
		border-radius: 3px;
	}

	.kick:hover { color: #dc2626; background: #fee2e2; }
	.dim { color: #9ca3af; font-size: 0.83rem; margin: 0; }

	/* panel */
	.panel {
		background: #fff;
		border: 1px solid #e5e7eb;
		border-radius: 10px;
		overflow: hidden;
	}

	.tabs {
		display: flex;
		border-bottom: 1px solid #e5e7eb;
	}

	.tabs button {
		flex: 1;
		padding: 11px 8px;
		background: none;
		border: none;
		border-bottom: 2px solid transparent;
		font-size: 0.86rem;
		font-weight: 500;
		cursor: pointer;
		color: #6b7280;
		transition: color 0.15s;
	}

	.tabs button:hover { color: #111; }
	.tabs button.on { color: #2563eb; border-bottom-color: #2563eb; }

	.tab-body { padding: 18px; }

	/* matches */
	.round-hdr {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 14px;
	}

	.matches { display: flex; flex-direction: column; gap: 8px; }

	.match {
		border: 1px solid #e5e7eb;
		border-radius: 8px;
		padding: 12px 14px;
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 10px;
		flex-wrap: wrap;
	}

	.match.done { background: #f0fdf4; border-color: #bbf7d0; }

	.players { display: flex; align-items: center; gap: 10px; font-size: 0.92rem; }
	.vs { color: #9ca3af; font-size: 0.78rem; font-weight: 600; }
	.w  { font-weight: 700; color: #065f46; }

	.result { font-size: 0.86rem; color: #065f46; font-weight: 500; }

	.done-msg {
		margin: 14px 0 0;
		font-size: 0.88rem;
		color: #065f46;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		border-radius: 6px;
		padding: 9px 12px;
	}

	/* history */
	.h-round { margin-bottom: 20px; }

	.h-label {
		font-size: 0.8rem;
		font-weight: 600;
		text-transform: uppercase;
		letter-spacing: 0.05em;
		color: #9ca3af;
		margin: 0 0 8px;
	}

	.h-row {
		display: flex;
		align-items: center;
		gap: 8px;
		padding: 7px 0;
		border-bottom: 1px solid #f3f4f6;
		font-size: 0.88rem;
		flex-wrap: wrap;
	}

	.h-winner { margin-left: auto; font-weight: 600; color: #2563eb; font-size: 0.83rem; }

	/* podium */
	.podium {
		display: flex;
		gap: 10px;
		margin-bottom: 20px;
		flex-wrap: wrap;
	}

	.podium-card {
		flex: 1;
		min-width: 110px;
		display: flex;
		flex-direction: column;
		align-items: center;
		padding: 14px 10px;
		border-radius: 10px;
		gap: 4px;
	}

	.podium-card span { font-size: 1.8rem; }
	.podium-card strong { font-size: 0.9rem; text-align: center; }
	.podium-card small { color: #6b7280; font-size: 0.78rem; }

	.gold   { background: #fefce8; border: 2px solid #fde68a; }
	.silver { background: #f8fafc; border: 2px solid #cbd5e1; }
	.bronze { background: #fff7ed; border: 2px solid #fed7aa; }

	/* rankings table */
	table { width: 100%; border-collapse: collapse; font-size: 0.9rem; }

	th, td { padding: 9px 12px; text-align: left; }

	th {
		font-size: 0.78rem;
		font-weight: 600;
		text-transform: uppercase;
		letter-spacing: 0.04em;
		color: #6b7280;
		border-bottom: 1px solid #e5e7eb;
	}

	tbody tr { border-bottom: 1px solid #f3f4f6; }
	tbody tr.top { background: #fffbeb; }
</style>
