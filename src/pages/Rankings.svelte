<script>
  import RankingList from '../components/rankings/RankingList.svelte';
  import { matches } from '../stores/matchStore.js';
  import { calculateRankings } from '../utils/rankingUtils.js';

  $: rankings = calculateRankings($matches);
</script>

<section class="rankings-page">
  <h1>Player Rankings</h1>
  <RankingList {rankings} />
</section>

<style>
  .rankings-page {
    max-width: 900px;
    margin: 0 auto;
    padding: 24px;
  }

  h1 {
    margin-bottom: 24px;
  }
</style>
