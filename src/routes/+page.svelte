<script>
	import { players } from '$lib/stores/players.js';
	import { tournaments } from '$lib/stores/tournaments.js';
	import { matches } from '$lib/stores/matches.js';

	let activeTournaments = $derived($tournaments.filter(t => t.status === 'active').length);
</script>

<svelte:head><title>Chess Tournament Manager</title></svelte:head>

<h1>♔ Chess Tournament Manager</h1>
<p class="sub">Organise tournaments, pair players, and track results.</p>

<div class="stats">
	<a href="/players" class="card">
		<span class="num">{$players.length}</span>
		<span class="lbl">♟ Players</span>
	</a>
	<a href="/tournaments" class="card">
		<span class="num">{$tournaments.length}</span>
		<span class="lbl">🏆 Tournaments</span>
	</a>
	<div class="card">
		<span class="num">{$matches.length}</span>
		<span class="lbl">⚔️ Matches Played</span>
	</div>
	<div class="card">
		<span class="num">{activeTournaments}</span>
		<span class="lbl">🔥 Active</span>
	</div>
</div>

<div class="actions">
	<a href="/players">+ Add Player</a>
	<a href="/tournaments">+ New Tournament</a>
</div>

<style>
	h1 { font-size: 1.75rem; margin-bottom: 6px; }
	.sub { color: #6b7280; margin: 0 0 32px; }

	.stats {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(190px, 1fr));
		gap: 14px;
		margin-bottom: 32px;
	}

	.card {
		background: #fff;
		border: 1px solid #e5e7eb;
		border-radius: 10px;
		padding: 20px;
		display: flex;
		flex-direction: column;
		gap: 6px;
		text-decoration: none;
		color: inherit;
		transition: box-shadow 0.15s;
	}

	.card:hover { box-shadow: 0 4px 14px rgba(0,0,0,0.08); }

	.num { font-size: 2rem; font-weight: 700; color: #2563eb; line-height: 1; }
	.lbl { font-size: 0.85rem; color: #6b7280; }

	.actions {
		display: flex;
		gap: 10px;
	}

	.actions a {
		background: #2563eb;
		color: #fff;
		text-decoration: none;
		padding: 9px 18px;
		border-radius: 6px;
		font-size: 0.9rem;
		font-weight: 500;
	}

	.actions a:hover { opacity: 0.85; }
</style>
