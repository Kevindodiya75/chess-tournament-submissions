<script>
  import Modal from '../UI/Modal.svelte';
  import SearchBar from '../UI/SearchBar.svelte';
  import Button from '../UI/Button.svelte';
  import Icon from '../UI/Icon.svelte';
  import { playerStore } from '../../stores/playerStore.js';
  import { tournamentStore } from '../../stores/tournamentStore.js';
  import { toastStore } from '../../stores/toastStore.js';

  // Svelte 5 runes
  let {
    show = $bindable(false),
    tournament = null
  } = $props();

  // Local state
  let searchQuery = $state('');
  let selectedIds = $state([]);

  // Sync selectedIds when modal is displayed
  $effect(() => {
    if (show && tournament) {
      selectedIds = [...(tournament.playerIds || [])];
      searchQuery = '';
    }
  });

  // Filter players based on search query
  let filteredPlayers = $derived.by(() => {
    const cleanSearch = searchQuery.trim().toLowerCase();
    if (!cleanSearch) return $playerStore;
    return $playerStore.filter(p => 
      p.name.toLowerCase().includes(cleanSearch) || 
      p.country.toLowerCase().includes(cleanSearch)
    );
  });

  // Helper properties
  let isMaxCapacityReached = $derived(selectedIds.length >= (tournament?.maxPlayers || 0));
  let isAllFilteredSelected = $derived.by(() => {
    if (filteredPlayers.length === 0) return false;
    return filteredPlayers.every(p => selectedIds.includes(p.id));
  });

  function togglePlayer(playerId) {
    if (selectedIds.includes(playerId)) {
      selectedIds = selectedIds.filter(id => id !== playerId);
    } else {
      if (isMaxCapacityReached) {
        toastStore.warning(`Cannot select more than ${tournament.maxPlayers} players for this tournament.`);
        return;
      }
      selectedIds = [...selectedIds, playerId];
    }
  }

  function handleSelectAll(event) {
    const checked = event.target.checked;
    if (checked) {
      const combined = new Set([...selectedIds]);
      const max = tournament.maxPlayers;
      
      for (const player of filteredPlayers) {
        if (combined.size >= max) {
          toastStore.warning(`Roster full: selected up to the maximum capacity of ${max} players.`);
          break;
        }
        combined.add(player.id);
      }
      selectedIds = [...combined];
    } else {
      // Unselect only the currently filtered players
      const filteredIds = filteredPlayers.map(p => p.id);
      selectedIds = selectedIds.filter(id => !filteredIds.includes(id));
    }
  }

  function handleSave() {
    const success = tournamentStore.registerPlayers(tournament.id, selectedIds);
    if (success) {
      show = false;
    }
  }
</script>

<Modal
  bind:show={show}
  title="Manage Registered Players"
  confirmText="Save Roster"
  onconfirm={handleSave}
>
  {#if tournament}
    <div class="manager-meta">
      <div class="meta-item">
        <strong>Tournament:</strong> {tournament.name}
      </div>
      <div class="meta-item flex-between">
        <span>Capacity:</span>
        <span class="capacity-count {isMaxCapacityReached ? 'capacity-full' : ''}">
          <strong>{selectedIds.length}</strong> / {tournament.maxPlayers} players
        </span>
      </div>
    </div>

    <!-- Search box -->
    <div class="search-section">
      <SearchBar bind:value={searchQuery} placeholder="Search players by name or country..." class="manager-search" />
    </div>

    <!-- Selection Roster -->
    <div class="roster-container">
      {#if $playerStore.length === 0}
        <div class="roster-empty">
          <Icon name="players" size={24} />
          <p>No players in registry. Go to Players page to register them first.</p>
        </div>
      {:else if filteredPlayers.length === 0}
        <div class="roster-empty">
          <Icon name="search" size={24} />
          <p>No players match your search filter.</p>
        </div>
      {:else}
        <!-- Select All Header -->
        <div class="roster-header">
          <label class="roster-item select-all-label">
            <input 
              type="checkbox" 
              checked={isAllFilteredSelected} 
              onchange={handleSelectAll}
              disabled={isMaxCapacityReached && !isAllFilteredSelected}
            />
            <span class="item-name select-all-text">Select All (Filtered)</span>
          </label>
        </div>

        <!-- Players Checklist -->
        <div class="roster-list">
          {#each filteredPlayers as player (player.id)}
            {@const isChecked = selectedIds.includes(player.id)}
            <label class="roster-item {isChecked ? 'selected' : ''}">
              <input 
                type="checkbox" 
                checked={isChecked} 
                onchange={() => togglePlayer(player.id)}
                disabled={!isChecked && isMaxCapacityReached}
              />
              <div class="player-info-row">
                <span class="item-name">{player.name}</span>
                <span class="item-details">({player.rating} ELO - {player.country})</span>
              </div>
            </label>
          {/each}
        </div>
      {/if}
    </div>
  {/if}
</Modal>

<style>
  .manager-meta {
    background-color: var(--bg-card-secondary);
    border-radius: var(--radius-md);
    padding: 0.75rem 1rem;
    display: flex;
    flex-direction: column;
    gap: 0.375rem;
    font-size: 0.875rem;
    margin-bottom: 1rem;
  }

  .flex-between {
    display: flex;
    justify-content: space-between;
    align-items: center;
  }

  .capacity-count strong {
    font-size: 1rem;
  }

  .capacity-full {
    color: var(--warning);
  }

  .search-section {
    margin-bottom: 1rem;
  }

  :global(.manager-search) {
    max-width: 100% !important;
  }

  .roster-container {
    border: 1px solid var(--border-color);
    border-radius: var(--radius-md);
    overflow: hidden;
    background-color: var(--bg-card);
  }

  .roster-header {
    background-color: var(--bg-card-secondary);
    border-bottom: 1px solid var(--border-color);
  }

  .select-all-label {
    padding: 0.75rem 1rem !important;
  }

  .select-all-text {
    font-weight: 600 !important;
    font-size: 0.875rem;
  }

  .roster-list {
    max-height: 240px;
    overflow-y: auto;
    display: flex;
    flex-direction: column;
  }

  .roster-item {
    display: flex;
    align-items: center;
    gap: 0.75rem;
    padding: 0.625rem 1rem;
    border-bottom: 1px solid var(--border-color);
    cursor: pointer;
    user-select: none;
    transition: background-color 0.15s;
  }

  .roster-item:last-child {
    border-bottom: none;
  }

  .roster-item:hover {
    background-color: var(--bg-card-hover);
  }

  .roster-item.selected {
    background-color: var(--primary-alpha);
  }

  .roster-item input[type='checkbox'] {
    width: 16px;
    height: 16px;
    accent-color: var(--primary);
    cursor: pointer;
  }

  .player-info-row {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    flex-wrap: wrap;
  }

  .item-name {
    font-size: 0.9375rem;
    font-weight: 500;
    color: var(--text-primary);
  }

  .item-details {
    font-size: 0.8125rem;
    color: var(--text-secondary);
  }

  .roster-empty {
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: 2rem 1rem;
    color: var(--text-muted);
    font-size: 0.875rem;
    text-align: center;
    gap: 0.5rem;
  }
</style>
