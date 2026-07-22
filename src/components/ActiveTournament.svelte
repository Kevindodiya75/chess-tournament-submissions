<script>
  import { onMount } from 'svelte';
  import { 
    getTournamentDetails, 
    generatePairings, 
    recordMatchResult, 
    simulateRoundMatches, 
    advanceTournamentRound, 
    getPlayers 
  } from '../api';
  import { Swords, Play, CheckCircle2, ChevronRight, Trophy, ArrowLeft, RotateCcw, AlertCircle } from 'lucide-svelte';

  export let tournamentId;
  export let onBack; // Return to tournament listing

  let tournament = null;
  let playersMap = {}; // id -> player object
  let standings = []; // sorted array of { playerId, points, wins, draws, losses }

  let feedbackMsg = '';
  let feedbackType = '';

  onMount(async () => {
    await loadTournamentData();
  });

  async function loadTournamentData() {
    try {
      const details = await getTournamentDetails(tournamentId);
      
      // Load all players to map details
      const allPlayers = await getPlayers();
      playersMap = {};
      allPlayers.forEach(p => {
        playersMap[p.id] = p;
      });

      tournament = details;
      calculateStandings();
    } catch (err) {
      console.error(err);
      showFeedback('Failed to load tournament gameplay data.', 'error');
    }
  }

  function showFeedback(msg, type = 'success') {
    feedbackMsg = msg;
    feedbackType = type;
    setTimeout(() => {
      feedbackMsg = '';
    }, 4000);
  }

  // Calculate current standings based on completed matches in this tournament
  function calculateStandings() {
    if (!tournament) return;

    const scores = {};
    const stats = {}; // wins, draws, losses

    // Initialize all participating players
    tournament.players.forEach(pId => {
      scores[pId] = 0;
      stats[pId] = { wins: 0, draws: 0, losses: 0 };
    });

    // Calculate points from historical matches
    tournament.matches.forEach(match => {
      const p1 = match.player1Id;
      const p2 = match.player2Id;
      
      if (match.result === 'bye') {
        if (scores[p1] !== undefined) {
          scores[p1] += 1;
          stats[p1].wins += 1;
        }
      } else {
        if (match.result === 'player1') {
          if (scores[p1] !== undefined) { scores[p1] += 1; stats[p1].wins += 1; }
          if (scores[p2] !== undefined) { stats[p2].losses += 1; }
        } else if (match.result === 'player2') {
          if (scores[p2] !== undefined) { scores[p2] += 1; stats[p2].wins += 1; }
          if (scores[p1] !== undefined) { stats[p1].losses += 1; }
        } else if (match.result === 'draw') {
          if (scores[p1] !== undefined) { scores[p1] += 0.5; stats[p1].draws += 1; }
          if (scores[p2] !== undefined) { scores[p2] += 0.5; stats[p2].draws += 1; }
        }
      }
    });

    // Also include results from CURRENT pairings if they are resolved (pre-finalized)
    tournament.pairings.forEach(pairing => {
      const p1 = pairing.player1Id;
      const p2 = pairing.player2Id;
      
      if (pairing.result === 'bye') {
        if (scores[p1] !== undefined) { scores[p1] += 1; }
      } else if (pairing.result === 'player1') {
        if (scores[p1] !== undefined) { scores[p1] += 1; }
      } else if (pairing.result === 'player2') {
        if (scores[p2] !== undefined) { scores[p2] += 1; }
      } else if (pairing.result === 'draw') {
        if (scores[p1] !== undefined) { scores[p1] += 0.5; }
        if (scores[p2] !== undefined) { scores[p2] += 0.5; }
      }
    });

    // Sort standings: Points desc, then ELO desc, then name asc
    standings = tournament.players.map(pId => {
      const player = playersMap[pId] || { name: 'Unknown Player', rating: 1200 };
      return {
        playerId: pId,
        name: player.name,
        rating: player.rating,
        points: scores[pId] || 0,
        wins: stats[pId]?.wins || 0,
        draws: stats[pId]?.draws || 0,
        losses: stats[pId]?.losses || 0
      };
    }).sort((a, b) => b.points - a.points || b.rating - a.rating || a.name.localeCompare(b.name));
  }

  // Generate round pairings on server
  async function handleGeneratePairings() {
    if (!tournament) return;
    try {
      await generatePairings(tournamentId);
      await loadTournamentData();
      showFeedback('Pairings generated randomly for this round!');
    } catch (err) {
      console.error(err);
      showFeedback('Failed to generate pairings.', 'error');
    }
  }

  // Set match winner manually
  async function recordResult(index, result) {
    if (!tournament) return;
    const pairing = tournament.pairings[index];
    try {
      await recordMatchResult(pairing.id, result);
      await loadTournamentData();
    } catch (err) {
      console.error(err);
      showFeedback('Failed to save match result.', 'error');
    }
  }

  // Simulate a single match with ELO-weighted probabilities in the frontend
  async function simulateMatch(index) {
    if (!tournament) return;
    const pairing = tournament.pairings[index];
    if (pairing.result === 'bye') return;

    const p1 = playersMap[pairing.player1Id];
    const p2 = playersMap[pairing.player2Id];
    if (!p1 || !p2) return;

    // ELO Probability Formula: P(p1 wins) = 1 / (1 + 10^((R2-R1)/400))
    const ratingDiff = p2.rating - p1.rating;
    const expectedP1 = 1 / (1 + Math.pow(10, ratingDiff / 400));
    
    // Draw probability (around 22%)
    const drawProb = 0.22;
    const winProbP1 = expectedP1 * (1 - drawProb);
    
    const rand = Math.random();
    let result = 'draw';
    if (rand < winProbP1) {
      result = 'player1';
    } else if (rand < winProbP1 + drawProb) {
      result = 'draw';
    } else {
      result = 'player2';
    }

    await recordResult(index, result);
  }

  // Simulate all pending matches via backend trigger
  async function handleSimulateAllMatches() {
    if (!tournament) return;
    try {
      await simulateRoundMatches(tournamentId);
      await loadTournamentData();
      showFeedback('Simulated outcomes for all pending matches!');
    } catch (err) {
      console.error(err);
      showFeedback('Simulation failed.', 'error');
    }
  }

  // Advance round or finish tournament
  async function advanceRound() {
    if (!tournament) return;

    // Ensure all pairings are resolved
    const unresolved = tournament.pairings.some(p => p.result === null);
    if (unresolved) {
      showFeedback('Please resolve all matches in the current round first.', 'error');
      return;
    }

    try {
      const res = await advanceTournamentRound(tournamentId);
      await loadTournamentData();
      if (res.completed) {
        showFeedback('Tournament finalized and player ratings updated!');
      } else {
        showFeedback(`Advanced to Round ${tournament.currentRound}!`);
      }
    } catch (err) {
      console.error(err);
      showFeedback('Failed to advance round.', 'error');
    }
  }

  // Reset a resolved match pairing
  async function resetMatchResult(index) {
    await recordResult(index, null);
  }
</script>

<div class="active-tournament-container fade-in-up">
  <!-- Header Bar -->
  <div class="header-bar">
    <button class="btn btn-secondary btn-back" on:click={onBack}>
      <ArrowLeft size={16} /> Back to Tournaments
    </button>
    <div class="header-title-container">
      {#if tournament}
        <h2 class="t-title">{tournament.name}</h2>
        <div class="t-badges">
          <span class="badge badge-{tournament.status}">{tournament.status}</span>
          <span class="badge badge-draft">{tournament.players?.length || 0} Players</span>
        </div>
      {/if}
    </div>
  </div>

  {#if feedbackMsg}
    <div class="feedback-toast {feedbackType}">
      <span>{feedbackMsg}</span>
    </div>
  {/if}

  {#if tournament}
    <div class="play-grid">
      <!-- Gameplay Match Panel -->
      <div class="glass-panel matches-panel">
        {#if tournament.status === 'active'}
          <div class="panel-header">
            <h3 class="panel-title">
              <Swords size={18} /> 
              Round {tournament.currentRound} of {tournament.totalRounds}
            </h3>
            
            {#if tournament.pairings.length > 0}
              <button class="btn btn-secondary btn-sm" on:click={handleSimulateAllMatches}>
                Simulate Pending
              </button>
            {/if}
          </div>

          <!-- Pairings List -->
          {#if tournament.pairings.length === 0}
            <div class="empty-pairings">
              <p class="mb-4">Round pairings haven't been generated yet.</p>
              <button class="btn btn-primary" on:click={handleGeneratePairings}>
                <Play size={16} /> Generate Pairings
              </button>
            </div>
          {:else}
            <div class="pairings-list mt-4">
              {#each tournament.pairings as p, index}
                <div class="match-card {p.result ? 'resolved' : 'pending'}">
                  <div class="match-header">
                    <span>Match #{index + 1}</span>
                    {#if p.result === 'bye'}
                      <span class="badge badge-draft">Bye</span>
                    {:else if p.result}
                      <span class="badge badge-completed">Completed</span>
                    {:else}
                      <span class="badge badge-active">In Progress</span>
                    {/if}
                  </div>

                  <div class="matchup">
                    <!-- Player 1 -->
                    <div class="match-player {p.result === 'player1' ? 'winner' : ''} {p.result === 'player2' ? 'loser' : ''}">
                      <span class="name">{playersMap[p.player1Id]?.name || 'Unknown'}</span>
                      <span class="rating">ELO {playersMap[p.player1Id]?.rating || 1200}</span>
                      <span class="score-pill">Pts: {standings.find(s => s.playerId === p.player1Id)?.points || 0}</span>
                    </div>

                    <div class="versus">VS</div>

                    <!-- Player 2 (or Bye) -->
                    {#if p.player2Id === null}
                      <div class="match-player bye">
                        <span class="name">BYE</span>
                        <span class="rating">—</span>
                        <span class="score-pill">—</span>
                      </div>
                    {:else}
                      <div class="match-player {p.result === 'player2' ? 'winner' : ''} {p.result === 'player1' ? 'loser' : ''}">
                        <span class="name">{playersMap[p.player2Id]?.name || 'Unknown'}</span>
                        <span class="rating">ELO {playersMap[p.player2Id]?.rating || 1200}</span>
                        <span class="score-pill">Pts: {standings.find(s => s.playerId === p.player2Id)?.points || 0}</span>
                      </div>
                    {/if}
                  </div>

                  <!-- Actions / Resolution -->
                  <div class="match-actions mt-3">
                    {#if p.result === 'bye'}
                      <div class="bye-resolution">
                        <span>Automatic bye point awarded to {playersMap[p.player1Id]?.name}.</span>
                      </div>
                    {:else if p.result === null}
                      <div class="resolution-buttons">
                        <button class="btn btn-secondary btn-sm" on:click={() => recordResult(index, 'player1')}>
                          White Wins
                        </button>
                        <button class="btn btn-secondary btn-sm" on:click={() => recordResult(index, 'draw')}>
                          Draw
                        </button>
                        <button class="btn btn-secondary btn-sm" on:click={() => recordResult(index, 'player2')}>
                          Black Wins
                        </button>
                        <button class="btn btn-accent btn-sm" on:click={() => simulateMatch(index)}>
                          Simulate
                        </button>
                      </div>
                    {:else}
                      <div class="resolution-result">
                        <span class="result-text">
                          {#if p.result === 'player1'}
                            🏆 Winner: {playersMap[p.player1Id]?.name}
                          {:else if p.result === 'player2'}
                            🏆 Winner: {playersMap[p.player2Id]?.name}
                          {:else}
                            🤝 Draw Match
                          {/if}
                        </span>
                        <button class="btn-icon btn-icon-primary" on:click={() => resetMatchResult(index)} title="Change Result">
                          <RotateCcw size={14} />
                        </button>
                      </div>
                    {/if}
                  </div>
                </div>
              {/each}
            </div>

            <!-- Advance Area -->
            <div class="advance-container mt-4">
              <button 
                class="btn btn-primary w-100" 
                on:click={advanceRound} 
                disabled={tournament.pairings.some(p => p.result === null)}
              >
                {#if tournament.currentRound >= tournament.totalRounds}
                  <Trophy size={16} /> Complete & Finalize Tournament
                {:else}
                  Next Round <ChevronRight size={16} />
                {/if}
              </button>
            </div>
          {/if}

        {:else if tournament.status === 'completed'}
          <!-- Completed Tournament View: Podium and Final Details -->
          <div class="completed-congrats">
            <Trophy class="gold-trophy-large" size={48} />
            <h3 class="completed-title">Tournament Concluded!</h3>
            <p class="completed-subtitle">Final ELO points have been adjusted and saved to the leaderboard.</p>
          </div>

          <!-- Chess Podium (1st, 2nd, 3rd) -->
          <div class="podium-container mt-4">
            <!-- 2nd Place (Silver) -->
            {#if standings[1]}
              <div class="podium-step step-2">
                <div class="podium-avatar silver">🥈</div>
                <div class="podium-player-name">{standings[1].name}</div>
                <div class="podium-points">{standings[1].points} pts</div>
                <div class="podium-block silver-block">
                  <span class="podium-rank">2</span>
                </div>
              </div>
            {/if}

            <!-- 1st Place (Gold) -->
            {#if standings[0]}
              <div class="podium-step step-1">
                <div class="podium-avatar gold">🥇</div>
                <div class="podium-player-name">{standings[0].name}</div>
                <div class="podium-points">{standings[0].points} pts</div>
                <div class="podium-block gold-block">
                  <span class="podium-rank">1</span>
                </div>
              </div>
            {/if}

            <!-- 3rd Place (Bronze) -->
            {#if standings[2]}
              <div class="podium-step step-3">
                <div class="podium-avatar bronze">🥉</div>
                <div class="podium-player-name">{standings[2].name}</div>
                <div class="podium-points">{standings[2].points} pts</div>
                <div class="podium-block bronze-block">
                  <span class="podium-rank">3</span>
                </div>
              </div>
            {/if}
          </div>

          <!-- All Matches Played Accordion/List -->
          <div class="matches-history-section mt-4">
            <h4 class="history-title">Match Archive</h4>
            <div class="history-list">
              {#each tournament.matches as m}
                <div class="history-row">
                  <span class="history-round">R{m.round}</span>
                  <div class="history-pairing">
                    <span class={m.result === 'player1' ? 'bold-win' : ''}>{playersMap[m.player1Id]?.name || 'Unknown'}</span>
                    <span class="vs">vs</span>
                    {#if m.player2Id === null}
                      <span class="bye">BYE</span>
                    {:else}
                      <span class={m.result === 'player2' ? 'bold-win' : ''}>{playersMap[m.player2Id]?.name || 'Unknown'}</span>
                    {/if}
                  </div>
                  <span class="history-result">
                    {#if m.result === 'bye'}
                      Bye
                    {:else if m.result === 'player1'}
                      White Win
                    {:else if m.result === 'player2'}
                      Black Win
                    {:else}
                      Draw
                    {/if}
                  </span>
                </div>
              {/each}
            </div>
          </div>
        {/if}
      </div>

      <!-- Right Standings Panel -->
      <div class="glass-panel standings-panel">
        <h3 class="panel-title"><Trophy size={18} /> Tournament Scoreboard</h3>
        
        <div class="table-container mt-4">
          <table class="custom-table">
            <thead>
              <tr>
                <th>Rank</th>
                <th>Player</th>
                <th>ELO</th>
                <th class="text-center">Points</th>
                <th class="text-center">W-D-L</th>
              </tr>
            </thead>
            <tbody>
              {#each standings as s, i}
                <tr class={s.points > 0 && i < 3 && tournament.status === 'completed' ? `row-podium-${i+1}` : ''}>
                  <td>
                    <span class="standings-rank">{i + 1}</span>
                  </td>
                  <td>
                    <span class="standings-name">{s.name}</span>
                  </td>
                  <td>
                    <span class="standings-elo">{s.rating}</span>
                  </td>
                  <td class="text-center">
                    <span class="standings-pts">{s.points}</span>
                  </td>
                  <td class="text-center">
                    <span class="standings-record">{s.wins}-{s.draws}-{s.losses}</span>
                  </td>
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  {/if}
</div>

<style>
  .active-tournament-container {
    max-width: 1200px;
    margin: 40px auto;
    padding: 0 20px;
  }

  .header-bar {
    display: flex;
    align-items: center;
    gap: 24px;
    margin-bottom: 30px;
  }

  .btn-back {
    flex-shrink: 0;
  }

  .header-title-container {
    display: flex;
    flex-direction: column;
    gap: 4px;
  }

  .t-title {
    font-size: 1.8rem;
    font-weight: 800;
  }

  .t-badges {
    display: flex;
    gap: 8px;
  }

  .play-grid {
    display: grid;
    grid-template-columns: 1fr 400px;
    gap: 30px;
    align-items: start;
  }

  .panel-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-bottom: 1px solid var(--glass-border);
    padding-bottom: 16px;
  }

  .panel-title {
    display: flex;
    align-items: center;
    gap: 10px;
    font-size: 1.2rem;
    font-weight: 600;
  }

  .empty-pairings {
    padding: 60px 20px;
    text-align: center;
    color: var(--text-secondary);
  }

  .mb-4 {
    margin-bottom: 16px;
  }
  .mt-3 {
    margin-top: 12px;
  }
  .mt-4 {
    margin-top: 20px;
  }

  /* Pairings cards */
  .pairings-list {
    display: flex;
    flex-direction: column;
    gap: 16px;
  }

  .match-card {
    background: rgba(0, 0, 0, 0.2);
    border: 1px solid var(--glass-border);
    border-radius: var(--radius-md);
    padding: 16px;
    transition: var(--transition-smooth);
  }

  .match-card.resolved {
    border-color: var(--success-glow);
    background: rgba(16, 185, 129, 0.02);
  }

  .match-card.pending {
    border-color: var(--glass-border);
  }

  .match-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    font-size: 0.8rem;
    color: var(--text-muted);
    font-weight: 600;
    margin-bottom: 12px;
  }

  .matchup {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
  }

  .match-player {
    flex: 1;
    display: flex;
    flex-direction: column;
    padding: 12px;
    background: rgba(255, 255, 255, 0.02);
    border: 1px solid var(--glass-border);
    border-radius: var(--radius-md);
    position: relative;
  }

  .match-player.winner {
    background: rgba(16, 185, 129, 0.08);
    border-color: var(--success);
  }

  .match-player.loser {
    opacity: 0.6;
  }

  .match-player.bye {
    background: rgba(255, 255, 255, 0.01);
    border-style: dashed;
    align-items: center;
    justify-content: center;
  }

  .match-player .name {
    font-weight: 700;
    font-size: 1rem;
    color: var(--text-primary);
  }

  .match-player .rating {
    font-size: 0.75rem;
    color: var(--accent);
    font-family: monospace;
    font-weight: bold;
    margin-top: 2px;
  }

  .score-pill {
    position: absolute;
    top: 10px;
    right: 10px;
    background: rgba(255, 255, 255, 0.05);
    padding: 2px 6px;
    border-radius: 4px;
    font-size: 0.7rem;
    color: var(--text-secondary);
  }

  .versus {
    font-family: var(--font-heading);
    font-size: 0.9rem;
    font-weight: bold;
    color: var(--text-muted);
    padding: 0 10px;
  }

  .bye-resolution {
    text-align: center;
    font-size: 0.85rem;
    color: var(--text-secondary);
    font-style: italic;
  }

  .resolution-buttons {
    display: grid;
    grid-template-columns: 1fr 1fr 1fr auto;
    gap: 8px;
  }

  .resolution-result {
    display: flex;
    justify-content: space-between;
    align-items: center;
    background: rgba(0, 0, 0, 0.2);
    padding: 8px 16px;
    border-radius: var(--radius-sm);
  }

  .result-text {
    font-weight: 600;
    font-size: 0.95rem;
  }

  .advance-container {
    border-top: 1px solid var(--glass-border);
    padding-top: 20px;
  }

  .w-100 {
    width: 100%;
  }

  .btn-sm {
    padding: 6px 12px;
    font-size: 0.85rem;
  }

  /* Podium Styles */
  .completed-congrats {
    text-align: center;
    padding: 20px 0;
  }

  :global(.gold-trophy-large) {
    color: var(--accent);
    filter: drop-shadow(0 0 12px rgba(245, 158, 11, 0.4));
    margin-bottom: 12px;
  }

  .completed-title {
    font-size: 1.6rem;
    font-weight: 800;
  }

  .completed-subtitle {
    font-size: 0.9rem;
    color: var(--text-secondary);
  }

  .podium-container {
    display: flex;
    justify-content: center;
    align-items: flex-end;
    gap: 16px;
    margin: 40px 0;
    height: 240px;
  }

  .podium-step {
    display: flex;
    flex-direction: column;
    align-items: center;
    flex: 1;
    max-width: 140px;
    text-align: center;
  }

  .podium-avatar {
    font-size: 2rem;
    margin-bottom: 8px;
    filter: drop-shadow(0 4px 8px rgba(0, 0, 0, 0.3));
    animation: bounce 2s infinite ease-in-out;
  }

  .step-1 .podium-avatar { animation-delay: 0s; }
  .step-2 .podium-avatar { animation-delay: 0.4s; }
  .step-3 .podium-avatar { animation-delay: 0.8s; }

  @keyframes bounce {
    0%, 100% { transform: translateY(0); }
    50% { transform: translateY(-8px); }
  }

  .podium-player-name {
    font-weight: 700;
    font-size: 0.95rem;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    width: 100%;
    color: var(--text-primary);
  }

  .podium-points {
    font-size: 0.8rem;
    font-weight: 600;
    color: var(--text-secondary);
    margin-bottom: 12px;
  }

  .podium-block {
    width: 100%;
    border-radius: var(--radius-md) var(--radius-md) 0 0;
    display: flex;
    align-items: center;
    justify-content: center;
    position: relative;
    box-shadow: 0 4px 15px rgba(0, 0, 0, 0.2);
  }

  .gold-block {
    height: 120px;
    background: linear-gradient(135deg, #ffd700, #ff8c00);
    border: 1px solid rgba(255, 215, 0, 0.3);
  }

  .silver-block {
    height: 90px;
    background: linear-gradient(135deg, #f5f5f7, #a9a9a9);
    border: 1px solid rgba(255, 255, 255, 0.2);
  }

  .bronze-block {
    height: 60px;
    background: linear-gradient(135deg, #b45309, #78350f);
    border: 1px solid rgba(180, 83, 9, 0.3);
  }

  .podium-rank {
    font-family: var(--font-heading);
    font-size: 2.2rem;
    font-weight: 800;
    color: rgba(15, 23, 42, 0.9);
  }

  .bronze-block .podium-rank {
    color: rgba(255, 255, 255, 0.8);
  }

  /* History list */
  .matches-history-section {
    border-top: 1px solid var(--glass-border);
    padding-top: 24px;
  }

  .history-title {
    font-size: 1.1rem;
    font-weight: 600;
    margin-bottom: 16px;
  }

  .history-list {
    display: flex;
    flex-direction: column;
    gap: 8px;
    max-height: 200px;
    overflow-y: auto;
    padding-right: 4px;
  }

  .history-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    background: rgba(0, 0, 0, 0.15);
    border: 1px solid var(--glass-border);
    padding: 10px 16px;
    border-radius: var(--radius-sm);
    font-size: 0.9rem;
  }

  .history-round {
    font-family: monospace;
    font-weight: bold;
    color: var(--primary);
    background: var(--primary-glow);
    padding: 2px 6px;
    border-radius: 4px;
  }

  .history-pairing {
    display: flex;
    gap: 8px;
    color: var(--text-secondary);
  }

  .history-pairing .bold-win {
    font-weight: 700;
    color: var(--text-primary);
  }

  .history-pairing .vs {
    color: var(--text-muted);
  }

  .history-result {
    font-weight: 600;
    color: var(--text-secondary);
  }

  /* Scoreboard Styles */
  .standings-rank {
    font-weight: bold;
    color: var(--text-secondary);
  }

  .standings-name {
    font-weight: 600;
  }

  .standings-elo {
    font-family: monospace;
    color: var(--accent);
    font-weight: bold;
  }

  .standings-pts {
    font-weight: 800;
    font-size: 1rem;
    color: var(--primary);
  }

  .standings-record {
    font-size: 0.8rem;
    color: var(--text-muted);
  }

  .row-podium-1 {
    background: rgba(255, 215, 0, 0.04);
  }
  .row-podium-2 {
    background: rgba(255, 255, 255, 0.03);
  }
  .row-podium-3 {
    background: rgba(180, 83, 9, 0.03);
  }

  .text-center {
    text-align: center;
  }

  /* Toast Feedback */
  .feedback-toast {
    position: fixed;
    bottom: 24px;
    right: 24px;
    background: var(--surface);
    border-left: 4px solid var(--primary);
    padding: 12px 24px;
    border-radius: var(--radius-sm);
    box-shadow: var(--shadow-lg);
    display: flex;
    align-items: center;
    z-index: 1000;
    font-weight: 500;
    animation: fadeInUp 0.3s ease-out;
  }

  .feedback-toast.success {
    border-left-color: var(--success);
    background: rgba(16, 185, 129, 0.1);
    backdrop-filter: blur(10px);
    border: 1px solid rgba(16, 185, 129, 0.2);
    border-left: 4px solid var(--success);
  }

  .feedback-toast.error {
    border-left-color: var(--error);
    background: rgba(239, 68, 68, 0.1);
    backdrop-filter: blur(10px);
    border: 1px solid rgba(239, 68, 68, 0.2);
    border-left: 4px solid var(--error);
  }

  @media (max-width: 900px) {
    .play-grid {
      grid-template-columns: 1fr;
    }
  }
</style>
