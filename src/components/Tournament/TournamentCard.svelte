<script>
  import Card from '../UI/Card.svelte';
  import Badge from '../UI/Badge.svelte';
  import Icon from '../UI/Icon.svelte';
  import Button from '../UI/Button.svelte';

  // Svelte 5 runes
  let {
    tournament, // Object with derived status
    onmanageplayers = null,
    ondetails = null,
    onedit = null,
    ondelete = null
  } = $props();

  // Map status to badge variants
  let badgeVariant = $derived.by(() => {
    switch (tournament.status) {
      case 'Upcoming': return 'warning';
      case 'Ongoing': return 'success';
      case 'Completed': return 'neutral';
      default: return 'info';
    }
  });
</script>

<Card class="tournament-card">
  <!-- Card Header -->
  <div class="card-header">
    <div class="title-section">
      <h3 class="tournament-name">{tournament.name}</h3>
      <Badge variant={badgeVariant}>{tournament.status}</Badge>
    </div>
    <div class="header-actions">
      <button class="icon-btn edit" onclick={onedit} title="Edit Tournament">
        <Icon name="edit" size={16} />
      </button>
      <button class="icon-btn delete" onclick={ondelete} title="Delete Tournament">
        <Icon name="delete" size={16} />
      </button>
    </div>
  </div>

  <!-- Card Body details -->
  <div class="card-body">
    <div class="detail-item">
      <Icon name="calendar" size={16} class="detail-icon" />
      <span>{tournament.date}</span>
    </div>
    
    <div class="detail-item">
      <Icon name="map-pin" size={16} class="detail-icon" />
      <span>{tournament.location}</span>
    </div>

    <!-- Players progression bar -->
    <div class="players-metric">
      <div class="metric-label">
        <span>Registered Players</span>
        <span class="counts">
          <strong>{tournament.playerIds.length}</strong> / {tournament.maxPlayers}
        </span>
      </div>
      <div class="progress-bar-bg">
        <div 
          class="progress-bar-fill" 
          style="width: {Math.min(100, (tournament.playerIds.length / tournament.maxPlayers) * 100)}%"
        ></div>
      </div>
    </div>
  </div>

  <!-- Card Actions -->
  <div class="card-footer">
    <Button variant="outline" size="sm" onclick={onmanageplayers} disabled={tournament.status === 'Completed'}>
      <Icon name="players" size={14} />
      Manage Players
    </Button>
    <Button variant="secondary" size="sm" onclick={ondetails}>
      Details
      <Icon name="chevron-right" size={14} />
    </Button>
  </div>
</Card>

<style>
  :global(.tournament-card) {
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    height: 100%;
    min-height: 240px;
    transition: transform 0.2s, box-shadow 0.2s;
  }

  :global(.tournament-card:hover) {
    transform: translateY(-2px);
    box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.05), 0 4px 6px -2px rgba(0, 0, 0, 0.02);
  }

  .card-header {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    margin-bottom: 1.25rem;
  }

  .title-section {
    display: flex;
    flex-direction: column;
    gap: 0.5rem;
    align-items: flex-start;
    max-width: 80%;
  }

  .tournament-name {
    margin: 0;
    font-size: 1.125rem;
    font-weight: 600;
    color: var(--text-primary);
    line-height: 1.35;
    word-break: break-word;
  }

  .header-actions {
    display: flex;
    gap: 0.25rem;
  }

  .icon-btn {
    background: transparent;
    border: none;
    cursor: pointer;
    color: var(--text-muted);
    padding: 0.25rem;
    border-radius: var(--radius-sm);
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.2s;
  }

  .icon-btn:hover {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
  }

  .icon-btn.delete:hover {
    color: var(--danger);
    background-color: var(--danger-alpha);
  }

  .card-body {
    display: flex;
    flex-direction: column;
    gap: 0.75rem;
    margin-bottom: 1.5rem;
  }

  .detail-item {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    font-size: 0.875rem;
    color: var(--text-secondary);
  }

  :global(.detail-icon) {
    color: var(--text-muted);
  }

  .players-metric {
    display: flex;
    flex-direction: column;
    gap: 0.375rem;
    margin-top: 0.5rem;
  }

  .metric-label {
    display: flex;
    justify-content: space-between;
    font-size: 0.8125rem;
    color: var(--text-secondary);
  }

  .counts {
    font-variant-numeric: tabular-nums;
  }

  .progress-bar-bg {
    width: 100%;
    height: 6px;
    background-color: var(--bg-card-secondary);
    border-radius: 999px;
    overflow: hidden;
  }

  .progress-bar-fill {
    height: 100%;
    background-color: var(--primary);
    border-radius: 999px;
    transition: width 0.3s ease;
  }

  .card-footer {
    display: flex;
    justify-content: space-between;
    gap: 0.75rem;
    border-top: 1px solid var(--border-color);
    padding-top: 1rem;
    margin-top: auto;
  }
</style>
