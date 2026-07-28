<script lang="ts">
let { data } = $props();
</script>

<h1>Chess Tournament Management System</h1>

<p class="subtitle">
    SvelteKit • Prisma ORM • PostgreSQL
</p>

<div class="dashboard">

    <div class="left">

        <section class="card">

            <h2>Player Statistics</h2>

            <div class="stats">

                <div class="stat">
                    <span>Total Players</span>
                    <strong>{data.playerStats.totalPlayers}</strong>
                </div>

                <div class="stat">
                    <span>Average Age</span>
                    <strong>{data.playerStats.averageAge}</strong>
                </div>

                <div class="stat">
                    <span>Average Rating</span>
                    <strong>{data.playerStats.averageRating}</strong>
                </div>

                <div class="stat">
                    <span>Highest Rated Player</span>
                    <strong>
                        {#if data.playerStats.highestRated}
                        {data.playerStats.highestRated.name}
                        {:else}
                        -
                        {/if}
                    </strong>
                </div>

                <div class="stat">
                    <span>Lowest Rated Player</span>
                    <strong>
                        {#if data.playerStats.lowestRated}
                        {data.playerStats.lowestRated.name}
                        {:else}
                        -
                        {/if}
                    </strong>
                </div>

            </div>

        </section>

        <section class="card">

            <h2>Tournament Statistics</h2>

            <div class="stats">

                <div class="stat">
                    <span>Total Tournaments</span>
                    <strong>{data.tournamentStats.totalTournaments}</strong>
                </div>

                <div class="stat">
                    <span>Upcoming</span>
                    <strong>{data.tournamentStats.upcoming}</strong>
                </div>

                <div class="stat">
                    <span>Completed</span>
                    <strong>{data.tournamentStats.completed}</strong>
                </div>

                <div class="stat">
                    <span>Total Registrations</span>
                    <strong>{data.tournamentStats.totalRegistrations}</strong>
                </div>

                <div class="stat">
                    <span>Total Matches</span>
                    <strong>{data.tournamentStats.totalMatches}</strong>
                </div>

            </div>

        </section>

    </div>

    <div class="right">
        <section class="card">

            <h2>Navigation</h2>

            <a href="/players">
                <button>Players</button>
            </a>

            <a href="/tournaments">
                <button>Tournaments</button>
            </a>

        </section>

        <section class="card">

            <h2>Implemented Features</h2>

            <ul>
                <li>Player Management</li>
                <li>Tournament Management</li>
                <li>Player Registration</li>
                <li>Tournament Editing</li>
                <li>Random Match Generation</li>
                <li>Random Pairing</li>
                <li>Random Winner Selection</li>
                <li>Tournament Rankings</li>
                <li>Status Tracking</li>
                <li>PostgreSQL Persistence</li>
            </ul>

        </section>

    </div>

</div>

<style>
h1 {
  text-align: center;
  margin-top: 30px;
  margin-bottom: 8px;
}

.subtitle {
  text-align: center;
  color: #666;
  margin-bottom: 30px;
}

.dashboard {
  display: grid;
  grid-template-columns: 3fr 1fr;
  gap: 20px;
  align-items: start;
}

.left,
.right {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.card {
  background: white;
  border: 1px solid #dcdcdc;
  border-radius: 8px;
  padding: 20px;
}

.card h2 {
  margin-top: 0;
  margin-bottom: 18px;
}

.stats {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.stat {
  display: flex;
  justify-content: space-between;
  padding: 10px 0;
  border-bottom: 1px solid #ececec;
}

.stat:last-child {
  border-bottom: none;
}

.stat span {
  color: #555;
}

.stat strong {
  font-weight: 600;
}

ul {
  margin: 0;
  padding-left: 18px;
  line-height: 2;
}

.right button {
  width: 100%;
  padding: 10px;
  margin-top: 10px;
  cursor: pointer;
}

a {
  text-decoration: none;
}
</style>
