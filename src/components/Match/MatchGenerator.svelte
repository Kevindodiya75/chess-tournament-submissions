<script>
  import { tournamentStore } from '../../stores/tournamentStore.js';
  import { matchStore, rankingsStore } from '../../stores/matchStore.js';
  import { playerStore } from '../../stores/playerStore.js';
  import { toastStore } from '../../stores/toastStore.js';
  import Button from '../UI/Button.svelte';
  import Icon from '../UI/Icon.svelte';
  import Card from '../UI/Card.svelte';
  import Badge from '../UI/Badge.svelte';

  // State
  let selectedTournamentId = $state('');
  let selectedRound = $state(1);

  // Get tournaments
  let tournaments = $derived(
    tournamentStore.getTournamentsWithStatus($matchStore)
  );

  // Selected tournament details
  let selectedTournament = $derived(
    tournaments.find(t => t.id === selectedTournamentId)
  );

  // Filter matches for the selected tournament
  let tournamentMatches = $derived(
    $matchStore.filter(m => m.tournamentId === selectedTournamentId)
  );

  // Get list of rounds in this tournament
  let roundsList = $derived.by(() => {
    const rounds = new Set(tournamentMatches.map(m => m.round));
    return Array.from(rounds).sort((a, b) => a - b);
  });

  // Automatically update selectedRound when new rounds are generated
  $effect(() => {
    if (roundsList.length > 0) {
      // Set to latest round by default if current selection is not valid
      if (!roundsList.includes(selectedRound)) {
        selectedRound = Math.max(...roundsList);
      }
    } else {
      selectedRound = 1;
    }
  });

  // Matches for the selected round
  let currentRoundMatches = $derived(
    tournamentMatches.filter(m => m.round === selectedRound)
  );

  // Check if all matches in the current round are completed
  let isCurrentRoundFinished = $derived.by(() => {
    if (currentRoundMatches.length === 0) return false;
    return currentRoundMatches.every(m => m.winnerId !== null);
  });

  // Map player IDs to player objects
  let playerMap = $derived.by(() => {
    const map = {};
    $playerStore.forEach(p => {
      map[p.id] = p;
    });
    return map;
  });

  function getPlayerName(id) {
    if (!id) return 'Bye';
    return playerMap[id]?.name || 'Unknown Player';
  }

  function getPlayerRating(id) {
    if (!id) return '';
    return playerMap[id]?.rating ? `(${playerMap[id].rating})` : '';
  }

  // Workflow triggers
  function generateRound() {
    if (!selectedTournamentId) return;
    
    const success = matchStore.generatePairings(selectedTournamentId);
    if (success) {
      // Update selected round to the new one
      const matches = matchStore.subscribe ? matchStore : []; // will run effect
    }
  }

  function handleSetWinner(matchId, winnerId) {
    matchStore.setWinner(matchId, winnerId);
  }

  function handleRandomizeWinners() {
    if (!selectedTournamentId) return;
    matchStore.randomizeWinners(selectedTournamentId, selectedRound);
  }
</script>

<div class="match-generator-section">
  <!-- Selector Card -->
  <Card class="selector-card">
    <div class="selector-row">
      <div class="selector-group">
        <label for="tournament-select" class="selector-label">Select Tournament</label>
        <select id="tournament-select" bind:value={selectedTournamentId} class="form-select">
          <option value="">-- Choose a Tournament --</option>
          {#each tournaments as t}
            <option value={t.id}>{t.name} ({t.status})</option>
          {/each}
        </select>
      </div>
      
      {#if selectedTournament && roundsList.length > 0}
        <div class="selector-group size-sm">
          <label for="round-select" class="selector-label">Round</label>
          <select id="round-select" bind:value={selectedRound} class="form-select">
            {#each roundsList as r}
              <option value={r}>Round {r}</option>
            {/each}
          </select>
        </div>
      {/if}
    </div>
  </Card>

  <!-- Pairing Workspaces -->
  {#if !selectedTournamentId}
    <div class="no-selection-state">
      <Icon name="matches" size={48} color="var(--text-muted)" />
      <h3>No Tournament Selected</h3>
      <p>Select an ongoing or upcoming tournament from the dropdown above to manage rounds and pairings.</p>
    </div>
  {:else}
    {@const registeredCount = selectedTournament.playerIds.length}
    {#if registeredCount < 2}
      <Card class="warning-workspace-card">
        <div class="warning-state">
          <Icon name="warning" size={32} color="var(--warning)" />
          <h4>Not Enough Registered Players</h4>
          <p>
            This tournament has only <strong>{registeredCount}</strong> player(s) registered. 
            You must register at least <strong>2</strong> players to generate match pairings.
          </p>
          <p class="sub-instructions">
            Go to the <strong>Tournaments</strong> tab, click <strong>Manage Players</strong> on this tournament card, and select players to register.
          </p>
        </div>
      </Card>
    {:else if tournamentMatches.length === 0}
      <!-- Step 1: Pairings Generator Panel -->
      <Card class="generator-workspace-card">
        <div class="generator-intro">
          <div class="trophy-pulse">
            <Icon name="tournaments" size={40} color="var(--primary)" />
          </div>
          <h3>Generate Round 1 Pairings</h3>
          <p>
            Start the tournament by generating random matchups for the <strong>{registeredCount}</strong> registered players.
            If there is an odd number of players, one player will receive a <strong>Bye</strong> (automatic win).
          </p>
          <Button onclick={generateRound} size="lg">
            <Icon name="matches" size={18} />
            Generate Pairings
          </Button>
        </div>
      </Card>
    {:else}
      <!-- Workflow step container -->
      <div class="matches-workspace">
        <div class="workspace-header">
          <div class="title-details">
            <h3 class="round-title">Round {selectedRound} Matchups</h3>
            <span class="completion-info">
              {#if isCurrentRoundFinished}
                <span class="status-finished"><Icon name="check-circle" size={14} /> Round Finished</span>
              {:else}
                <span class="status-pending"><Icon name="info" size={14} /> Recording Results</span>
              {/if}
            </span>
          </div>

          <div class="header-actions">
            {#if !isCurrentRoundFinished}
              <Button variant="outline" size="sm" onclick={handleRandomizeWinners}>
                <Icon name="rankings" size={14} />
                Randomize Winners
              </Button>
            {/if}

            {#if isCurrentRoundFinished && selectedRound === Math.max(...roundsList) && selectedTournament.status !== 'Completed'}
              <Button variant="primary" size="sm" onclick={generateRound}>
                <Icon name="plus" size={14} />
                Generate Round {selectedRound + 1}
              </Button>
            {/if}
          </div>
        </div>

        <!-- Pairings List -->
        <div class="pairings-list">
          {#each currentRoundMatches as match, index (match.id)}
            <div class="match-card {match.winnerId !== null ? 'match-completed' : ''}">
              <div class="match-meta">
                <span class="match-badge">Board {match.matchNumber}</span>
                <span class="match-time"><Icon name="calendar" size={12} /> {match.time}</span>
              </div>
              
              <div class="matchup-row">
                <!-- Player 1 -->
                <div class="player-block p1-block {match.winnerId === match.player1Id ? 'winner' : ''} {match.winnerId !== null && match.winnerId !== match.player1Id && match.winnerId !== 'draw' ? 'loser' : ''}">
                  <span class="player-name">{getPlayerName(match.player1Id)}</span>
                  <span class="player-rating">{getPlayerRating(match.player1Id)}</span>
                </div>

                <div class="vs-divider">VS</div>

                <!-- Player 2 -->
                <div class="player-block p2-block {match.winnerId === match.player2Id ? 'winner' : ''} {match.winnerId !== null && match.winnerId !== match.player2Id && match.winnerId !== 'draw' ? 'loser' : ''}">
                  {#if match.player2Id === null}
                    <span class="player-name bye-text">Bye</span>
                    <span class="player-rating"></span>
                  {:else}
                    <span class="player-name">{getPlayerName(match.player2Id)}</span>
                    <span class="player-rating">{getPlayerRating(match.player2Id)}</span>
                  {/if}
                </div>
              </div>

              <!-- Winner selector buttons -->
              <div class="match-outcome-section">
                <span class="outcome-label">Result:</span>
                <div class="outcome-buttons">
                  {#if match.player2Id === null}
                    <!-- Bye win is locked -->
                    <Badge variant="info">Bye Assigned</Badge>
                  {:else}
                    <!-- Normal match result selection -->
                    <button 
                      class="outcome-btn {match.winnerId === match.player1Id ? 'active p1-win' : ''}"
                      onclick={() => handleSetWinner(match.id, match.player1Id)}
                    >
                      Player 1 Win
                    </button>
                    <button 
                      class="outcome-btn {match.winnerId === 'draw' ? 'active draw-win' : ''}"
                      onclick={() => handleSetWinner(match.id, 'draw')}
                    >
                      Draw
                    </button>
                    <button 
                      class="outcome-btn {match.winnerId === match.player2Id ? 'active p2-win' : ''}"
                      onclick={() => handleSetWinner(match.id, match.player2Id)}
                    >
                      Player 2 Win
                    </button>
                    {#if match.winnerId !== null}
                      <button 
                        class="outcome-btn reset-btn"
                        onclick={() => handleSetWinner(match.id, null)}
                        title="Reset result"
                      >
                        Reset
                      </button>
                    {/if}
                  {/if}
                </div>
              </div>
            </div>
          {/each}
        </div>
      </div>
    {/if}
  {/if}
</div>

<style>
  .match-generator-section {
    display: flex;
    flex-direction: column;
    gap: 1.5rem;
  }

  .selector-row {
    display: flex;
    gap: 1rem;
    align-items: center;
    flex-wrap: wrap;
  }

  .selector-group {
    display: flex;
    flex-direction: column;
    gap: 0.375rem;
    flex-grow: 1;
  }

  .selector-group.size-sm {
    flex-grow: 0;
    min-width: 120px;
  }

  .selector-label {
    font-size: 0.8125rem;
    font-weight: 600;
    color: var(--text-secondary);
    text-transform: uppercase;
    letter-spacing: 0.05em;
  }

  .no-selection-state {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 4rem 1.5rem;
    text-align: center;
    border: 1px solid var(--border-color);
    background-color: var(--bg-card);
    border-radius: var(--radius-lg);
  }

  .no-selection-state h3 {
    margin: 1rem 0 0.5rem 0;
  }

  .no-selection-state p {
    margin: 0;
    max-width: 360px;
    font-size: 0.875rem;
  }

  .warning-state {
    display: flex;
    flex-direction: column;
    align-items: center;
    text-align: center;
    padding: 2rem 1.5rem;
  }

  .warning-state h4 {
    margin: 0.75rem 0 0.5rem 0;
    font-size: 1.125rem;
  }

  .warning-state p {
    margin: 0 0 1rem 0;
    font-size: 0.9375rem;
    max-width: 440px;
  }

  .sub-instructions {
    font-size: 0.8125rem !important;
    color: var(--text-muted) !important;
  }

  .generator-intro {
    display: flex;
    flex-direction: column;
    align-items: center;
    text-align: center;
    padding: 3rem 1.5rem;
  }

  .trophy-pulse {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 80px;
    height: 80px;
    border-radius: 50%;
    background-color: var(--primary-alpha);
    margin-bottom: 1.25rem;
  }

  .generator-intro h3 {
    margin: 0 0 0.5rem 0;
    font-size: 1.25rem;
  }

  .generator-intro p {
    margin: 0 0 1.5rem 0;
    font-size: 0.9375rem;
    max-width: 440px;
    color: var(--text-secondary);
  }

  .matches-workspace {
    display: flex;
    flex-direction: column;
    gap: 1.25rem;
  }

  .workspace-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 1rem;
  }

  .title-details {
    display: flex;
    align-items: center;
    gap: 1rem;
    flex-wrap: wrap;
  }

  .round-title {
    margin: 0;
    font-size: 1.25rem;
    font-weight: 700;
  }

  .status-finished {
    font-size: 0.8125rem;
    font-weight: 600;
    color: var(--success);
    display: inline-flex;
    align-items: center;
    gap: 0.25rem;
    background-color: var(--success-alpha);
    padding: 0.25rem 0.5rem;
    border-radius: 4px;
  }

  .status-pending {
    font-size: 0.8125rem;
    font-weight: 600;
    color: var(--warning);
    display: inline-flex;
    align-items: center;
    gap: 0.25rem;
    background-color: var(--warning-alpha);
    padding: 0.25rem 0.5rem;
    border-radius: 4px;
  }

  .header-actions {
    display: flex;
    align-items: center;
    gap: 0.75rem;
  }

  .pairings-list {
    display: grid;
    grid-template-columns: 1fr;
    gap: 1rem;
  }

  @media (min-width: 1024px) {
    .pairings-list {
      grid-template-columns: repeat(2, 1fr);
    }
  }

  .match-card {
    background-color: var(--bg-card);
    border: 1px solid var(--border-color);
    border-radius: var(--radius-lg);
    padding: 1.25rem;
    display: flex;
    flex-direction: column;
    gap: 1rem;
    transition: all 0.2s;
  }

  .match-card:hover {
    box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
  }

  .match-completed {
    border-color: var(--success-border);
    background-color: rgba(16, 185, 129, 0.01);
  }

  .match-meta {
    display: flex;
    justify-content: space-between;
    align-items: center;
    font-size: 0.75rem;
    color: var(--text-muted);
    border-bottom: 1px solid var(--border-color);
    padding-bottom: 0.5rem;
  }

  .match-badge {
    font-weight: 700;
    color: var(--primary);
    text-transform: uppercase;
    letter-spacing: 0.05em;
  }

  .match-time {
    display: flex;
    align-items: center;
    gap: 0.25rem;
  }

  .matchup-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 1rem;
    padding: 0.25rem 0;
  }

  .player-block {
    flex: 1;
    display: flex;
    flex-direction: column;
    padding: 0.5rem 0.75rem;
    border-radius: var(--radius-sm);
    background-color: var(--bg-card-secondary);
    min-width: 0;
  }

  .p1-block {
    align-items: flex-start;
    text-align: left;
  }

  .p2-block {
    align-items: flex-end;
    text-align: right;
  }

  .player-name {
    font-size: 0.9375rem;
    font-weight: 600;
    color: var(--text-primary);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    width: 100%;
  }

  .player-rating {
    font-size: 0.75rem;
    color: var(--text-muted);
    margin-top: 0.125rem;
  }

  .bye-text {
    color: var(--text-muted) !important;
    font-style: italic;
  }

  .vs-divider {
    font-size: 0.75rem;
    font-weight: 700;
    color: var(--text-muted);
    background-color: var(--bg-body);
    width: 28px;
    height: 28px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
    border: 1px solid var(--border-color);
  }

  /* Outcomes selection styling */
  .player-block.winner {
    background-color: var(--success-alpha);
    border-left: 3px solid var(--success);
  }
  .p2-block.winner {
    border-left: none;
    border-right: 3px solid var(--success);
  }

  .player-block.loser {
    opacity: 0.6;
  }

  .match-outcome-section {
    display: flex;
    align-items: center;
    gap: 0.75rem;
    border-top: 1px dashed var(--border-color);
    padding-top: 0.75rem;
  }

  .outcome-label {
    font-size: 0.8125rem;
    font-weight: 600;
    color: var(--text-secondary);
  }

  .outcome-buttons {
    display: flex;
    align-items: center;
    gap: 0.375rem;
    flex-grow: 1;
  }

  .outcome-btn {
    flex: 1;
    padding: 0.375rem 0.5rem;
    font-family: inherit;
    font-size: 0.75rem;
    font-weight: 600;
    background-color: var(--bg-card-secondary);
    color: var(--text-secondary);
    border: 1px solid var(--border-color);
    border-radius: var(--radius-sm);
    cursor: pointer;
    transition: all 0.15s;
    text-align: center;
  }

  .outcome-btn:hover {
    background-color: var(--bg-card-hover);
    color: var(--text-primary);
  }

  .outcome-btn.active.p1-win,
  .outcome-btn.active.p2-win {
    background-color: var(--success);
    color: #fff;
    border-color: var(--success);
  }

  .outcome-btn.active.draw-win {
    background-color: var(--text-secondary);
    color: var(--bg-card);
    border-color: var(--text-secondary);
  }

  .reset-btn {
    flex-grow: 0;
    flex-shrink: 0;
    flex-basis: auto;
    width: auto;
    color: var(--danger);
    border-color: transparent;
    background: transparent;
  }

  .reset-btn:hover {
    background-color: var(--danger-alpha);
    color: var(--danger);
  }
</style>
