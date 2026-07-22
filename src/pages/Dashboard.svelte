<script>
    import { players, tournaments, matches } from "../stores/tournamentStore";

    $: totalPlayers = $players.length;
    $: totalTournaments = $tournaments.length;
    $: totalMatches = $matches.length;

    $: topPlayer =
        $players.length > 0
            ? [...$players].sort((a, b) => Number(b.rating) - Number(a.rating))[0]
            : null;

    $: recentTournament =
        $tournaments.length > 0
            ? $tournaments[$tournaments.length - 1]
            : null;

    $: recentMatch =
        $matches.length > 0
            ? $matches[$matches.length - 1]
            : null;

    function playerNames(ids) {
        if (!ids) return "No Players";

        return ids
            .map(id => $players.find(p => p.id === id)?.name)
            .filter(Boolean)
            .join(", ");
    }
</script>

<div class="dashboard">

    <section class="hero">

        <div>

            <h1>♟ Chess Tournament Dashboard</h1>

            <p>
                Manage tournaments, Players, Matches and Rankings
                from one professional dashboard.
            </p>

        </div>

        <div class="hero-badge">

            <span>🟢 Tournament System Online</span>

        </div>

    </section>

    <section class="stats">

        <div class="stat-card blue">

            <div class="icon">👥</div>

            <div>

                <h2>{totalPlayers}</h2>

                <p>Total Players</p>

            </div>

        </div>

        <div class="stat-card green">

            <div class="icon">🏆</div>

            <div>

                <h2>{totalTournaments}</h2>

                <p>Tournaments</p>

            </div>

        </div>

        <div class="stat-card orange">

            <div class="icon">♟</div>

            <div>

                <h2>{totalMatches}</h2>

                <p>Matches</p>

            </div>

        </div>

        <div class="stat-card purple">

            <div class="icon">🥇</div>

            <div>

                <h2>{topPlayer ? topPlayer.name : "-"}</h2>

                <p>Current Leader</p>

            </div>

        </div>

    </section>

    <section class="grid">

        <div class="panel">

            <div class="panel-header">

                <h2>🔥 Live Tournament</h2>

                <span class="live">LIVE</span>

            </div>

            {#if recentTournament}

                <div class="info">

                    <h3>{recentTournament.tournamentName}</h3>

                    <p>📍 {recentTournament.location}</p>

                    <p>📅 {recentTournament.date}</p>

                    <p>🏆 {recentTournament.type}</p>

                    <p>

                        👥

                        {playerNames(recentTournament.players)}

                    </p>

                </div>

            {:else}

                <div class="empty">

                    No Tournament Available

                </div>

            {/if}

        </div>

        <div class="panel">

            <div class="panel-header">

                <h2>⚔ Recent Match</h2>

            </div>

            {#if recentMatch}

                <div class="match-box">

                    <div class="player">

                        <span>⚪ White</span>

                        <h3>{recentMatch.white}</h3>

                    </div>

                    <div class="vs">

                        VS

                    </div>

                    <div class="player">

                        <span>⚫ Black</span>

                        <h3>{recentMatch.black}</h3>

                    </div>

                </div>

                <div class="winner">

                    🏆 Winner

                    <strong>{recentMatch.winner}</strong>

                </div>

            {:else}

                <div class="empty">

                    No Matches Played

                </div>

            {/if}

        </div>

    </section>

</div>

<style>

*{

box-sizing:border-box;

}

body{

margin:0;

}

.dashboard{

padding:30px;

background:#0f172a;

min-height:100vh;

color:white;

font-family:Inter,sans-serif;

}

.hero{

display:flex;

justify-content:space-between;

align-items:center;

margin-bottom:35px;

background:#1e293b;

padding:25px 35px;

border-radius:20px;

border:1px solid #334155;

}

.hero h1{

margin:0;

font-size:36px;

}

.hero p{

color:#cbd5e1;

margin-top:10px;

}

.hero-badge{

background:#16a34a;

padding:10px 20px;

border-radius:30px;

font-weight:600;

}

.stats{

display:grid;

grid-template-columns:repeat(4,1fr);

gap:25px;

margin-bottom:35px;

}

.stat-card{

display:flex;

align-items:center;

gap:20px;

padding:25px;

border-radius:18px;

transition:.3s;

cursor:pointer;

}

.stat-card:hover{

transform:translateY(-6px);

}

.icon{

font-size:45px;

}

.stat-card h2{

margin:0;

font-size:34px;

}

.stat-card p{

margin:5px 0 0;

color:#e2e8f0;

}

.blue{

background:#2563eb;

}

.green{

background:#16a34a;

}

.orange{

background:#ea580c;

}

.purple{

background:#7c3aed;

}

.grid{

display:grid;

grid-template-columns:2fr 1.3fr;

gap:25px;

}

.panel{

background:#1e293b;

border-radius:18px;

padding:25px;

border:1px solid #334155;

}

.panel-header{

display:flex;

justify-content:space-between;

align-items:center;

margin-bottom:20px;

}

.live{

background:red;

padding:6px 12px;

border-radius:20px;

font-size:12px;

font-weight:bold;

}

.info h3{

margin:0 0 15px;

font-size:28px;

}

.info p{

margin:10px 0;

color:#cbd5e1;

}

.match-box{

display:flex;

justify-content:space-between;

align-items:center;

margin-top:20px;

}

.player{

text-align:center;

}

.player h3{

margin-top:10px;

font-size:26px;

}

.vs{

font-size:34px;

font-weight:bold;

color:#fbbf24;

}

.winner{

margin-top:30px;

padding:18px;

background:#0f172a;

border-radius:12px;

text-align:center;

font-size:18px;

}

.empty{

padding:50px;

text-align:center;

color:#94a3b8;

}
.bottom-grid{

display:grid;

grid-template-columns:1fr 1fr;

gap:25px;

margin-top:25px;

margin-bottom:25px;

}

.rank-item{

display:flex;

align-items:center;

gap:18px;

padding:15px;

margin-bottom:12px;

background:#0f172a;

border-radius:12px;

transition:.3s;

}

.rank-item:hover{

background:#334155;

}

.rank{

font-size:28px;

width:60px;

text-align:center;

}

.rank-info{

display:flex;

flex-direction:column;

}

.rank-info small{

color:#94a3b8;

margin-top:5px;

}

.stats-list{

display:flex;

flex-direction:column;

gap:18px;

}

.stat-row{

display:flex;

justify-content:space-between;

padding:15px;

background:#0f172a;

border-radius:10px;

}

table{

width:100%;

border-collapse:collapse;

margin-top:15px;

}

th{

background:#334155;

padding:15px;

text-align:left;

}

td{

padding:15px;

border-bottom:1px solid #334155;

}

tr:hover{

background:#0f172a;

}

@media(max-width:1200px){

.stats{

grid-template-columns:repeat(2,1fr);

}

.grid{

grid-template-columns:1fr;

}

.bottom-grid{

grid-template-columns:1fr;

}

}

@media(max-width:700px){

.stats{

grid-template-columns:1fr;

}

.hero{

flex-direction:column;

align-items:flex-start;

gap:20px;

}

.hero h1{

font-size:28px;

}

.dashboard{

padding:15px;

}

.player h3{

font-size:18px;

}

.info h3{

font-size:22px;

}

.match-box{

flex-direction:column;

gap:15px;

}

}
</style>