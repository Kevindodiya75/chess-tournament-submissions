<script>
    import Navbar from '$lib/nav-bar.svelte'
</script>

<Navbar />
<title>Chess Tournament Management System</title>
<div class="hero">
    <h2>Welcome to the Chess Tournament Management System</h2>
    <p>
        Organize chess tournaments effortlessly. Register players, create tournaments,
        generate pairings, simulate matches, and view rankings—all in one place.
    </p>
    <a href="/Tournament">Manage Tournament</a>
</div>
<div class="features">
    <div class="card">
        <h3>Manage Participants</h3>
        <p>Add, edit, and reomve players participating in chess tournaments.</p>
    </div>
    <div class="card">
        <h3>Tournament Management</h3>
        <p>Create tournaments, select participants, and organize competitions.</p>
    </div>
    <div class="card">
        <h3>Automatic Parining and Result Declaration</h3>
        <p>Generate match Parinings automatically and determine winners round by round <br>
        View tournaments results, match history, and final rankings instantly.</p>
    </div>
</div>
<div class="about">
    <h2>About the System</h2>
    <p>The Chess Tournament Management System is designed to simplify tournament
            organization. It enables administrators to manage participants,
            conduct knockout tournaments, generate results automatically,
            and display final rankings with minimal effort.</p>
</div>
<footer>
    <p>2026 Chess Tournament Management System. All Rights Reserved.</p>
</footer>

<style>
    .hero{
        margin: 10px;

    }
    footer,
    .hero,
    .about{
        text-align: center;
        font-weight: 300;
        margin: 0 auto;
        padding: 6px 16px;
        border-radius: 12px;
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
    }
    .hero{
        padding-bottom: 20px;
    }
    .hero a{
        text-decoration: none;
        color: black;
        padding: 6px 16px;
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
    }
    .hero a:hover{
        background-color: blue;
        color: white;
        padding: 6px 16px;
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
    }
</style>