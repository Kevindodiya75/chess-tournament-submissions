<script>
  import MatchGenerator from '../components/matches/MatchGenerator.svelte';
  import MatchList from '../components/matches/MatchList.svelte';
  import { matches } from '../stores/matchStore.js';
</script>

<section class="matches-page">
  <h1>Match Management</h1>

  <MatchGenerator />

  <div class="list-section">
    <MatchList matches={$matches} />
  </div>
</section>

<style>
  .matches-page {
    max-width: 900px;
    margin: 0 auto;
    padding: 24px;
  }

  h1 {
    margin-bottom: 24px;
  }

  .list-section {
    margin-top: 24px;
  }
</style>
