<script>
	import { invalidateAll } from '$app/navigation';

	let { data } = $props();

	let selectedPlayerId = $state('');
	let addError = $state('');
	let roundError = $state('');
	let generating = $state(false);

	const medals = ['🥇', '🥈', '🥉'];

	function roundsOf(matches) {
		const rounds = new Map();
		for (const m of matches) {
			if (!rounds.has(m.round)) rounds.set(m.round, []);
			rounds.get(m.round).push(m);
		}
		return [...rounds.entries()].sort((a, b) => a[0] - b[0]);
	}

	async function addPlayer(event) {
		event.preventDefault();
		addError = '';
		if (!selectedPlayerId) {
			addError = 'Choose a player to add.';
			return;
		}
		const res = await fetch(`/api/tournaments/${data.tournament.id}/players`, {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ playerId: Number(selectedPlayerId) })
		});
		if (!res.ok) {
			const body = await res.json();
			addError = body.error ?? 'Failed to add player.';
			return;
		}
		selectedPlayerId = '';
		await invalidateAll();
	}

	async function removePlayer(playerId) {
		const res = await fetch(`/api/tournaments/${data.tournament.id}/players/${playerId}`, {
			method: 'DELETE'
		});
		if (res.ok) await invalidateAll();
	}

	async function generateRound() {
		roundError = '';
		generating = true;
		try {
			const res = await fetch(`/api/tournaments/${data.tournament.id}/matches`, {
				method: 'POST'
			});
			if (!res.ok) {
				const body = await res.json();
				roundError = body.error ?? 'Failed to generate round.';
				return;
			}
			await invalidateAll();
		} finally {
			generating = false;
		}
	}

	async function removeTournament() {
		if (!confirm('Delete this tournament and all its matches?')) return;
		const res = await fetch(`/api/tournaments/${data.tournament.id}`, { method: 'DELETE' });
		if (res.ok) window.location.href = '/tournaments';
	}
</script>

<a href="/tournaments" class="muted">&larr; All tournaments</a>

<h1>{data.tournament.name}</h1>
<p>
	<span class={`badge status-${data.tournament.status}`}>{data.tournament.status}</span>
	{#if data.tournament.description}<span class="muted"> — {data.tournament.description}</span
		>{/if}
</p>

<div class="card">
	<h2>Registered players ({data.tournamentPlayers.length})</h2>

	<form class="inline" onsubmit={addPlayer}>
		<div class="field">
			<label for="player-select">Add player</label>
			<select id="player-select" bind:value={selectedPlayerId}>
				<option value="">Select a player…</option>
				{#each data.availablePlayers as p (p.id)}
					<option value={p.id}>{p.name} ({p.rating})</option>
				{/each}
			</select>
		</div>
		<button type="submit">Add to tournament</button>
	</form>
	{#if addError}<p class="error">{addError}</p>{/if}
	{#if data.availablePlayers.length === 0 && data.tournamentPlayers.length === 0}
		<p class="muted">
			No players exist yet. <a href="/players">Create some players</a> first.
		</p>
	{/if}

	{#if data.tournamentPlayers.length > 0}
		<table>
			<thead>
				<tr>
					<th>Name</th>
					<th>Rating</th>
					<th></th>
				</tr>
			</thead>
			<tbody>
				{#each data.tournamentPlayers as p (p.id)}
					<tr>
						<td>{p.name}</td>
						<td>{p.rating}</td>
						<td class="row-actions">
							<button class="danger" onclick={() => removePlayer(p.id)}>Remove</button>
						</td>
					</tr>
				{/each}
			</tbody>
		</table>
	{/if}
</div>

<div class="card">
	<h2>Matches</h2>
	<p class="muted">
		Generating a round randomly pairs all registered players and randomly decides a winner for
		each pairing.
	</p>
	<button onclick={generateRound} disabled={generating || data.tournamentPlayers.length < 2}>
		{generating ? 'Generating…' : `Generate random round ${data.matches.length ? '' : '1'}`}
	</button>
	{#if roundError}<p class="error">{roundError}</p>{/if}

	{#if data.matches.length === 0}
		<p class="muted">No matches yet.</p>
	{:else}
		{#each roundsOf(data.matches) as [round, matches] (round)}
			<h3>Round {round}</h3>
			<table>
				<thead>
					<tr>
						<th>Player 1</th>
						<th>Player 2</th>
						<th>Winner</th>
					</tr>
				</thead>
				<tbody>
					{#each matches as m (m.id)}
						<tr>
							<td>{m.player1_name}</td>
							<td>{m.is_bye ? '(bye)' : m.player2_name}</td>
							<td><strong>{m.winner_name}</strong></td>
						</tr>
					{/each}
				</tbody>
			</table>
		{/each}
	{/if}
</div>

<div class="card">
	<h2>Rankings</h2>
	{#if data.standings.length === 0}
		<p class="muted">Add players and generate rounds to see rankings.</p>
	{:else}
		<div class="podium">
			{#each data.standings.slice(0, 3) as s, i (s.player.id)}
				<div class="place {['first', 'second', 'third'][i]}">
					<div class="medal">{medals[i]}</div>
					<div><strong>{s.player.name}</strong></div>
					<div class="muted">{s.wins}W – {s.losses}L</div>
				</div>
			{/each}
		</div>

		<table>
			<thead>
				<tr>
					<th>#</th>
					<th>Player</th>
					<th>Wins</th>
					<th>Losses</th>
					<th>Played</th>
				</tr>
			</thead>
			<tbody>
				{#each data.standings as s, i (s.player.id)}
					<tr>
						<td>{i + 1}</td>
						<td>{s.player.name}</td>
						<td>{s.wins}</td>
						<td>{s.losses}</td>
						<td>{s.played}</td>
					</tr>
				{/each}
			</tbody>
		</table>
	{/if}
</div>

<button class="danger" onclick={removeTournament}>Delete tournament</button>
