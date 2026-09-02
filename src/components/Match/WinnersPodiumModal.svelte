<script>
  export let isOpen = false;
  export let standings = [];
  export let tournamentName = '';
  export let onClose;

  $: top3 = standings.slice(0, 3);
  $: first = top3[0];
  $: second = top3[1];
  $: third = top3[2];
</script>

{#if isOpen}
  <div class="modal-backdrop" on:click={onClose}>
    <div class="modal-card glass-panel" on:click|stopPropagation>
      <div class="trophy-header">
        <div class="confetti">🎉 👑 🎉</div>
        <h2>TOURNAMENT CHAMPIONS</h2>
        <p class="t-name">{tournamentName}</p>
      </div>

      <div class="podium-container">
        <!-- 2nd Place -->
        {#if second}
          <div class="podium-step step-2">
            <div class="crown silver">🥈</div>
            <div class="player-name">{second.name}</div>
            <div class="player-points">{second.points} PTS</div>
            <div class="pedestal pedestal-2">2</div>
          </div>
        {/if}

        <!-- 1st Place -->
        {#if first}
          <div class="podium-step step-1">
            <div class="crown gold">👑</div>
            <div class="player-name">{first.name}</div>
            <div class="player-points">{first.points} PTS</div>
            <div class="pedestal pedestal-1">1</div>
          </div>
        {/if}

        <!-- 3rd Place -->
        {#if third}
          <div class="podium-step step-3">
            <div class="crown bronze">🥉</div>
            <div class="player-name">{third.name}</div>
            <div class="player-points">{third.points} PTS</div>
            <div class="pedestal pedestal-3">3</div>
          </div>
        {/if}
      </div>

      <div class="modal-footer">
        <button class="btn-primary" on:click={onClose}>Close Standings</button>
      </div>
    </div>
  </div>
{/if}

<style>
  .modal-backdrop {
    position: fixed; top: 0; left: 0; width: 100vw; height: 100vh;
    background-color: rgba(0, 0, 0, 0.85); backdrop-filter: blur(12px);
    display: flex; justify-content: center; align-items: center; z-index: 1100; padding: 1rem;
  }
  .modal-card {
    background: linear-gradient(180deg, rgba(22, 30, 46, 0.95) 0%, rgba(9, 13, 20, 0.98) 100%);
    border: 2px solid var(--accent-gold); border-radius: var(--radius-lg);
    width: 100%; max-width: 540px; box-shadow: 0 0 50px rgba(245, 158, 11, 0.35);
    overflow: hidden; text-align: center; padding: 2.5rem 2rem 2rem 2rem;
    animation: podiumPop 0.3s cubic-bezier(0.16, 1, 0.3, 1);
  }
  @keyframes podiumPop {
    from { opacity: 0; transform: scale(0.9) translateY(20px); }
    to { opacity: 1; transform: scale(1) translateY(0); }
  }
  .confetti { font-size: 1.8rem; margin-bottom: 0.3rem; }
  .trophy-header h2 {
    font-family: var(--font-heading); font-size: 1.8rem;
    background: var(--accent-gold-gradient);
    -webkit-background-clip: text; -webkit-text-fill-color: transparent;
    letter-spacing: 0.08em; font-weight: 900;
  }
  .t-name { font-size: 0.95rem; color: var(--text-secondary); margin-bottom: 2.5rem; font-weight: 600; }

  .podium-container {
    display: flex; justify-content: center; align-items: flex-end; gap: 0.9rem; margin-bottom: 2rem; height: 240px;
  }
  .podium-step { display: flex; flex-direction: column; align-items: center; flex: 1; }
  .crown { font-size: 2.2rem; line-height: 1; margin-bottom: 0.3rem; }
  .player-name { font-weight: 800; font-size: 0.95rem; color: var(--text-primary); margin-bottom: 0.2rem; }
  .player-points { font-size: 0.85rem; color: var(--accent-gold); font-weight: 900; margin-bottom: 0.6rem; }

  .pedestal {
    width: 100%; display: flex; align-items: center; justify-content: center;
    font-family: var(--font-heading); font-size: 2rem; font-weight: 900;
    border-radius: var(--radius-md) var(--radius-md) 0 0;
    box-shadow: 0 -4px 15px rgba(255, 255, 255, 0.1);
  }
  .pedestal-1 { height: 130px; background: linear-gradient(180deg, #fbbf24 0%, #b45309 100%); color: #090d14; box-shadow: var(--gold-glow); }
  .pedestal-2 { height: 100px; background: linear-gradient(180deg, #cbd5e1 0%, #475569 100%); color: #090d14; }
  .pedestal-3 { height: 75px; background: linear-gradient(180deg, #f59e0b 0%, #78350f 100%); color: #090d14; }

  .modal-footer { display: flex; justify-content: center; }
</style>
