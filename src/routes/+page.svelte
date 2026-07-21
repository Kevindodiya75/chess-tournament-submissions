<div class="hero">

    <div class="left">

        <span class="welcome">
            👋 Welcome
        </span>

        <h1>
            Chess Tournament
            <br>
            Management System
        </h1>

        <p>
            Organize, manage and track chess tournaments,
            players, matches and rankings with ease.
        </p>

        <div class="buttons">

            <a href="/dashboard" class="primary">
                🚀 Go to Dashboard
            </a>

            <a href="#quick" class="secondary">
                ℹ Learn More
            </a>

        </div>

    </div>

    <div class="right">

        <img
            src="https://images.unsplash.com/photo-1528819622765-d6bcf132f793?w=1200"
            alt="Chess"
        >

    </div>

</div>

<br><br>

<section id="quick">

<h2>⚡ Quick Access</h2>

<div class="cards">

<a href="/players" class="card">
<h2>👤</h2>
<h3>Players</h3>
<p>Manage Players</p>
</a>

<a href="/tournaments" class="card">
<h2>🏆</h2>
<h3>Tournaments</h3>
<p>Create Tournaments</p>
</a>

<a href="/tournament-players" class="card">
<h2>👥</h2>
<h3>Tournament Players</h3>
<p>Assign Players</p>
</a>

<a href="/matches" class="card">
<h2>⚔</h2>
<h3>Matches</h3>
<p>Generate Matches</p>
</a>

<a href="/rankings" class="card">
<h2>🥇</h2>
<h3>Rankings</h3>
<p>View Rankings</p>
</a>

</div>

</section>

<style>

.cards{

display:grid;

grid-template-columns:repeat(auto-fit,minmax(230px,1fr));

gap:25px;

margin-top:30px;

}

.card{

background:white;

border-radius:18px;

padding:30px;

text-decoration:none;

color:#111827;

box-shadow:0 10px 25px rgba(0,0,0,.08);

transition:.3s;

}

.card:hover{

transform:translateY(-8px);

background:#2563eb;

color:white;

}

.card h2{

font-size:45px;

margin-bottom:15px;

}

.card h3{

font-size:25px;

margin-bottom:10px;

}

.card p{

color:#64748b;

}

.card:hover p{

color:white;

}

section h2{

font-size:38px;

margin-bottom:15px;

}

</style>