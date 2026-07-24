<script>
  import { players } from '../stores/playerStore.js';
  import { tournaments } from '../stores/tournamentStore.js';
  import { matches } from '../stores/matchStore.js';

  $: completedMatches = $matches.filter(function (match) {
    return match.status === 'Completed';
  }).length;

  $: pendingMatches = $matches.filter(function (match) {
    return match.status === 'Pending';
  }).length;
</script>

<section class="dashboard-page">
  <h1>Dashboard</h1>

  <div class="statistics-grid">
    <article class="statistic-card">
      <span>Total Players</span>
      <strong>{$players.length}</strong>
    </article>

    <article class="statistic-card">
      <span>Total Tournaments</span>
      <strong>{$tournaments.length}</strong>
    </article>

    <article class="statistic-card">
      <span>Total Matches</span>
      <strong>{$matches.length}</strong>
    </article>

    <article class="statistic-card">
      <span>Completed Matches</span>
      <strong>{completedMatches}</strong>
    </article>

    <article class="statistic-card">
      <span>Pending Matches</span>
      <strong>{pendingMatches}</strong>
    </article>
  </div>
</section>

<style>
  .dashboard-page {
    max-width: 1000px;
    margin: 0 auto;
    padding: 24px;
  }

  h1 {
    margin-bottom: 24px;
  }

  .statistics-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
    gap: 16px;
  }

  .statistic-card {
    display: flex;
    flex-direction: column;
    gap: 10px;
    padding: 20px;
    border: 1px solid #d1d5db;
    border-radius: 8px;
    background: white;
  }

  .statistic-card strong {
    color: #2563eb;
    font-size: 2rem;
  }
</style>
