<script>
	import { onMount } from 'svelte';

	let totalPlayers = $state(0);
	let totalTournaments = $state(0);
	let totalMatches = $state(0);

	let topPlayerName = $state("No Player");
	let topPlayerRating = $state(0);

	async function loadDashboard() {
		try {
			const response = await fetch('/api/dashboard');
			const data = await response.json();

			console.log("Dashboard Data:", data);

			totalPlayers = data.totalPlayers;
			totalTournaments = data.totalTournaments;
			totalMatches = data.totalMatches;

			if (data.topPlayer) {
				topPlayerName = data.topPlayer.name;
				topPlayerRating = data.topPlayer.rating;
			}
		} catch (err) {
			console.error(err);
		}
	}

	onMount(() => {
		loadDashboard();
	});
</script>

<h1 class="title">
	♟ Chess Tournament Dashboard
</h1>

<p class="subtitle">
	Welcome to the Chess Tournament Management System
</p>

<!-- Statistics -->

<div class="stats">

	<div class="stat-card">
		<div class="icon">👤</div>
		<h3>Total Players</h3>
		<h1>{totalPlayers}</h1>
	</div>

	<div class="stat-card">
		<div class="icon">🏆</div>
		<h3>Total Tournaments</h3>
		<h1>{totalTournaments}</h1>
	</div>

	<div class="stat-card">
		<div class="icon">⚔</div>
		<h3>Total Matches</h3>
		<h1>{totalMatches}</h1>
	</div>

	<div class="stat-card">
		<div class="icon">🥇</div>
		<h3>Top Player</h3>
		<h2>{topPlayerName}</h2>
		<p>Rating : {topPlayerRating}</p>
	</div>

</div>

<!-- Quick Access -->

<div class="cards">

	<a href="/players" class="card">
		<h2>👤</h2>
		<h3>Players</h3>
		<p>Manage Players</p>
	</a>

	<a href="/tournaments" class="card">
		<h2>🏆</h2>
		<h3>Tournaments</h3>
		<p>Manage Tournaments</p>
	</a>

	<a href="/tournament-players" class="card">
		<h2>👥</h2>
		<h3>Tournament Players</h3>
		<p>Assign Players</p>
	</a>

	<a href="/matches" class="card">
		<h2>⚔</h2>
		<h3>Matches</h3>
		<p>Manage Matches</p>
	</a>

	<a href="/rankings" class="card">
		<h2>🥇</h2>
		<h3>Rankings</h3>
		<p>View Rankings</p>
	</a>

</div>

<style>

.title{
	text-align:center;
	font-size:45px;
	margin-top:30px;
	margin-bottom:10px;
	color:#1e293b;
}

.subtitle{
	text-align:center;
	font-size:18px;
	color:#666;
	margin-bottom:40px;
}

.stats{
	display:grid;
	grid-template-columns:repeat(auto-fit,minmax(220px,1fr));
	gap:25px;
	margin-bottom:50px;
}

.stat-card{
	background:white;
	padding:25px;
	border-radius:15px;
	text-align:center;
	box-shadow:0 8px 20px rgba(0,0,0,.15);
	transition:.3s;
}

.stat-card:hover{
	transform:translateY(-8px);
}

.icon{
	font-size:45px;
	margin-bottom:15px;
}

.stat-card h3{
	color:#666;
	margin-bottom:10px;
}

.stat-card h1{
	font-size:42px;
	color:#2563eb;
}

.stat-card h2{
	font-size:28px;
	color:#2563eb;
}

.stat-card p{
	color:#555;
}

.cards{
	display:grid;
	grid-template-columns:repeat(auto-fit,minmax(220px,1fr));
	gap:30px;
}

.card{
	background:white;
	text-decoration:none;
	color:black;
	padding:35px;
	border-radius:15px;
	text-align:center;
	box-shadow:0 8px 20px rgba(0,0,0,.15);
	transition:.3s;
}

.card:hover{
	transform:translateY(-10px);
	background:#1e3a8a;
	color:white;
}

.card h2{
	font-size:50px;
	margin-bottom:20px;
}

.card h3{
	font-size:24px;
	margin-bottom:15px;
}

.card p{
	color:gray;
}

.card:hover p{
	color:white;
}

</style>