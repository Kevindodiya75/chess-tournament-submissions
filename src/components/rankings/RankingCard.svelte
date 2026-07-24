<script>
  export let ranking;
  export let position;
</script>

<article class="ranking-card">
  <div class="position">#{position}</div>
  <div class="ranking-details">
    <h3>{ranking.playerName}</h3>
    <p><strong>Points:</strong> {ranking.points}</p>
    <p><strong>Wins:</strong> {ranking.wins}</p>
    <p><strong>Losses:</strong> {ranking.losses}</p>
    <p><strong>Draws:</strong> {ranking.draws}</p>
  </div>
</article>

<style>
  .ranking-card {
    display: flex;
    gap: 16px;
    padding: 16px;
    border: 1px solid #d1d5db;
    border-radius: 8px;
    background: white;
  }

  .position {
    display: grid;
    width: 42px;
    height: 42px;
    place-items: center;
    border-radius: 50%;
    color: white;
    background: #2563eb;
    font-weight: bold;
  }

  h3 {
    margin: 0 0 10px;
  }

  p {
    display: inline-block;
    margin: 4px 12px 4px 0;
  }
</style>
