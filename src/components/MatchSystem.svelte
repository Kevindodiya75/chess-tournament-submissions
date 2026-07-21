<script>
  export let selectedTournament;
  export let players = [];
  export let matches = [];
  export let onSimulateMatches;

  $: activeMatches = matches.filter(m => m.tournamentId === selectedTournament?.id);

  $: rankings = (() => {
    if (!selectedTournament) return [];
    let winsMap = {};
    selectedTournament.playerIds.forEach(id => winsMap[id] = 0);
    
    activeMatches.forEach(m => {
      if (m.winnerId) winsMap[m.winnerId] = (winsMap[m.winnerId] || 0) + 1;
    });

    return players
      .filter(p => selectedTournament.playerIds.includes(p.id))
      .map(p => ({ ...p, wins: winsMap[p.id] || 0 }))
      .sort((a, b) => b.wins - a.wins || b.rating - a.rating);
  })();
</script>

<div class="card">
  <h2>⚔️ Match Simulation & Leaderboard</h2>
  
  {#if !selectedTournament}
    <p class="warning">⚠️ Please select a tournament from the Tournament tab first!</p>
  {:else}
    <div class="action-bar">
      <p>Selected Tournament: <strong>{selectedTournament.name}</strong></p>
      <button on:click={onSimulateMatches}>🎲 Randomize Pairings & Simulate</button>
    </div>

    {#if activeMatches.length > 0}
      <h3>Match Results</h3>
      <div class="matches-grid">
        {#each activeMatches as match}
          <div class="match-box">
            <span>{match.player1.name} vs {match.player2.name}</span>
            <span class="winner">🏆 Winner: {match.winnerId === match.player1.id ? match.player1.name : match.player2.name}</span>
          </div>
        {/each}
      </div>

      <h3>🥇 Final Top 3 Podium</h3>
      {#if rankings.length >= 3}
        <div class="podium">
          <div class="place second">
            <span>🥈 2nd</span>
            <strong>{rankings[1].name}</strong>
          </div>
          <div class="place first">
            <span>🥇 1st</span>
            <strong>{rankings[0].name}</strong>
          </div>
          <div class="place third">
            <span>🥉 3rd</span>
            <strong>{rankings[2].name}</strong>
          </div>
        </div>
      {/if}
    {/if}
  {/if}
</div>

<style>
  .card { background: #1e293b; padding: 20px; border-radius: 10px; }
  .warning { color: #f59e0b; font-weight: bold; }
  .action-bar { display: flex; justify-content: space-between; align-items: center; background: #0f172a; padding: 12px; border-radius: 6px; margin-bottom: 20px; }
  button { background: #8b5cf6; color: white; border: none; padding: 10px 16px; border-radius: 6px; cursor: pointer; font-weight: bold; }
  .matches-grid { display: flex; flex-direction: column; gap: 8px; margin-bottom: 25px; }
  .match-box { background: #0f172a; padding: 10px 15px; border-radius: 6px; display: flex; justify-content: space-between; border-left: 4px solid #8b5cf6; }
  .winner { color: #4ade80; font-weight: bold; }
  .podium { display: flex; justify-content: center; align-items: flex-end; gap: 10px; height: 130px; margin-top: 15px; }
  .place { padding: 10px; border-radius: 8px 8px 0 0; text-align: center; width: 110px; display: flex; flex-direction: column; justify-content: flex-end; }
  .first { background: #f59e0b; color: black; height: 110px; font-weight: bold; }
  .second { background: #94a3b8; color: black; height: 85px; }
  .third { background: #b45309; color: white; height: 60px; }
</style>