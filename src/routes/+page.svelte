<script>
</script>

<div class="home-container">
    <div class="home-content">
        <h1>♞ Chess Tournament Management System</h1>
        <p class="subtitle">Manage players, tournaments, matches, and rankings all in one place.</p>

        <div class="features-grid">
            <div class="feature-card">
                <div class="feature-icon">👥</div>
                <h3>Player Management</h3>
                <p>Create, edit, and manage chess players with their ratings and information.</p>
                <a href="/players" class="btn-feature">Go to Players</a>
            </div>

            <div class="feature-card">
                <div class="feature-icon">🏆</div>
                <h3>Tournament Management</h3>
                <p>Organize tournaments, add players, and manage tournament status.</p>
                <a href="/tournaments" class="btn-feature">Go to Tournaments</a>
            </div>

            <div class="feature-card">
                <div class="feature-icon">♚</div>
                <h3>Match Management</h3>
                <p>Generate random matches, select winners, or let the system decide randomly.</p>
                <a href="/matches" class="btn-feature">Go to Matches</a>
            </div>

            <div class="feature-card">
                <div class="feature-icon">🏅</div>
                <h3>Rankings</h3>
                <p>View real-time rankings with win rates and tournament statistics.</p>
                <a href="/rankings" class="btn-feature">Go to Rankings</a>
            </div>
        </div>

        <div class="getting-started">
            <h2>Getting Started</h2>
            <ol>
                <li>Create players in the <a href="/players">Players</a> section</li>
                <li>Create a tournament in the <a href="/tournaments">Tournaments</a> section</li>
                <li>Add players to your tournament</li>
                <li>Start the tournament</li>
                <li>Generate matches in the <a href="/matches">Matches</a> section</li>
                <li>Record match results and winners</li>
                <li>View final rankings in the <a href="/rankings">Rankings</a> section</li>
            </ol>
        </div>
    </div>
</div>

<style>
    .home-container {
        max-width: 1200px;
        margin: 0 auto;
        padding: 40px 20px;
    }

    .home-content {
        text-align: center;
    }

    h1 {
        color: #2c3e50;
        font-size: 48px;
        margin-bottom: 10px;
    }

    .subtitle {
        color: #7f8c8d;
        font-size: 18px;
        margin-bottom: 40px;
    }

    .features-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
        gap: 20px;
        margin-bottom: 60px;
    }

    .feature-card {
        background-color: white;
        border-radius: 8px;
        padding: 30px 20px;
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        transition: transform 0.3s ease, box-shadow 0.3s ease;
    }

    .feature-card:hover {
        transform: translateY(-5px);
        box-shadow: 0 8px 20px rgba(0, 0, 0, 0.15);
    }

    .feature-icon {
        font-size: 48px;
        margin-bottom: 15px;
    }

    .feature-card h3 {
        color: #2c3e50;
        margin: 15px 0;
        font-size: 20px;
    }

    .feature-card p {
        color: #7f8c8d;
        line-height: 1.6;
        margin-bottom: 20px;
    }

    .btn-feature {
        display: inline-block;
        background-color: #3498db;
        color: white;
        padding: 10px 20px;
        border-radius: 4px;
        text-decoration: none;
        transition: background-color 0.3s ease;
    }

    .btn-feature:hover {
        background-color: #2980b9;
    }

    .getting-started {
        background-color: #ecf0f1;
        padding: 30px;
        border-radius: 8px;
        text-align: left;
        max-width: 600px;
        margin: 0 auto;
    }

    .getting-started h2 {
        color: #2c3e50;
        margin-top: 0;
    }

    .getting-started ol {
        line-height: 2;
    }

    .getting-started a {
        color: #3498db;
        text-decoration: none;
    }

    .getting-started a:hover {
        text-decoration: underline;
    }
</style>
