<script>
  import { playerStore } from '../../stores/playerStore.js';
  import { globalSearchStore } from '../../stores/routeStore.js';
  import Table from '../UI/Table.svelte';
  import Button from '../UI/Button.svelte';
  import Icon from '../UI/Icon.svelte';
  import Modal from '../UI/Modal.svelte';
  import SearchBar from '../UI/SearchBar.svelte';
  import EmptyState from '../UI/EmptyState.svelte';
  import PlayerForm from './PlayerForm.svelte';

  // Local filter states
  let localSearch = $state('');
  let sortKey = $state('rating');
  let sortDirection = $state('desc'); // 'asc' | 'desc'
  
  // Pagination
  let currentPage = $state(1);
  const itemsPerPage = 8;

  // Modals state
  let showEditModal = $state(false);
  let showDeleteConfirm = $state(state => false);
  let selectedPlayer = $state(null);

  // Combine global search and local search
  let activeSearch = $derived(($globalSearchStore || localSearch).trim().toLowerCase());

  // Filtered and sorted players
  let filteredPlayers = $derived.by(() => {
    let result = [...$playerStore];

    // Filter
    if (activeSearch) {
      result = result.filter(p => 
        p.name.toLowerCase().includes(activeSearch) || 
        p.country.toLowerCase().includes(activeSearch)
      );
    }

    // Sort
    result.sort((a, b) => {
      let valA = a[sortKey];
      let valB = b[sortKey];

      if (typeof valA === 'string') {
        valA = valA.toLowerCase();
        valB = valB.toLowerCase();
      }

      if (valA < valB) return sortDirection === 'asc' ? -1 : 1;
      if (valA > valB) return sortDirection === 'asc' ? 1 : -1;
      return 0;
    });

    return result;
  });

  // Paginated players
  let totalPages = $derived(Math.max(1, Math.ceil(filteredPlayers.length / itemsPerPage)));
  let displayedPlayers = $derived.by(() => {
    const start = (currentPage - 1) * itemsPerPage;
    return filteredPlayers.slice(start, start + itemsPerPage);
  });

  // Watch filters to reset page
  $effect(() => {
    // Access reactive values to trigger effect
    const _search = activeSearch;
    const _sort = sortKey + sortDirection;
    currentPage = 1;
  });

  // Action Triggers
  function triggerAddPlayer() {
    selectedPlayer = null;
    showEditModal = true;
  }

  function triggerEditPlayer(player) {
    selectedPlayer = player;
    showEditModal = true;
  }

  function triggerDeletePlayer(player) {
    selectedPlayer = player;
    showDeleteConfirm = true;
  }

  function confirmDelete() {
    if (selectedPlayer) {
      playerStore.deletePlayer(selectedPlayer.id);
      showDeleteConfirm = false;
      selectedPlayer = null;
    }
  }

  const tableHeaders = [
    { key: 'name', label: 'Player Name', sortable: true },
    { key: 'age', label: 'Age', sortable: true, align: 'center' },
    { key: 'rating', label: 'ELO Rating', sortable: true, align: 'center' },
    { key: 'country', label: 'Country', sortable: true },
    { key: 'actions', label: 'Actions', sortable: false, align: 'right', width: '120px' }
  ];
</script>

<div class="player-list-section">
  <!-- Controls Area -->
  <div class="list-controls">
    <SearchBar bind:value={localSearch} placeholder="Search players by name or country..." />
    <Button onclick={triggerAddPlayer}>
      <Icon name="plus" size={16} />
      Add Player
    </Button>
  </div>

  {#if filteredPlayers.length === 0}
    <EmptyState 
      title={activeSearch ? "No players match your search" : "No players registered yet"}
      description={activeSearch ? "Try adjusting your spelling or searching for a different keyword." : "Add chess players to the global registry so they can be registered in tournaments."}
      icon="players"
      actionText={activeSearch ? "" : "Add First Player"}
      actionCallback={activeSearch ? null : triggerAddPlayer}
    />
  {:else}
    <!-- Data Table -->
    <div class="table-card">
      <Table 
        headers={tableHeaders} 
        bind:sortKey={sortKey} 
        bind:sortDirection={sortDirection}
      >
        {#each displayedPlayers as player (player.id)}
          <tr>
            <td>
              <div class="player-cell">
                <span class="player-avatar">
                  {player.name.charAt(0).toUpperCase()}
                </span>
                <span class="player-name">{player.name}</span>
              </div>
            </td>
            <td style="text-align: center;">{player.age}</td>
            <td style="text-align: center;">
              <span class="rating-badge">{player.rating}</span>
            </td>
            <td>
              <div class="country-cell">
                <Icon name="country" size={14} color="var(--text-muted)" class="country-icon" />
                {player.country}
              </div>
            </td>
            <td style="text-align: right;">
              <div class="actions-cell">
                <button 
                  class="action-btn edit" 
                  onclick={() => triggerEditPlayer(player)} 
                  title="Edit Player"
                >
                  <Icon name="edit" size={16} />
                </button>
                <button 
                  class="action-btn delete" 
                  onclick={() => triggerDeletePlayer(player)} 
                  title="Delete Player"
                >
                  <Icon name="delete" size={16} />
                </button>
              </div>
            </td>
          </tr>
        {/each}
      </Table>

      <!-- Pagination footer -->
      {#if totalPages > 1}
        <div class="pagination">
          <span class="pagination-info">
            Showing Page <strong>{currentPage}</strong> of {totalPages} ({filteredPlayers.length} total)
          </span>
          <div class="pagination-buttons">
            <Button 
              variant="secondary" 
              size="sm" 
              disabled={currentPage === 1} 
              onclick={() => currentPage--}
            >
              <Icon name="chevron-left" size={16} />
              Prev
            </Button>
            <Button 
              variant="secondary" 
              size="sm" 
              disabled={currentPage === totalPages} 
              onclick={() => currentPage++}
            >
              Next
              <Icon name="chevron-right" size={16} />
            </Button>
          </div>
        </div>
      {/if}
    </div>
  {/if}
</div>

<!-- Forms and Modals -->
<PlayerForm bind:show={showEditModal} player={selectedPlayer} />

<Modal
  bind:show={showDeleteConfirm}
  title="Confirm Player Deletion"
  confirmText="Delete"
  cancelText="Cancel"
  isDanger={true}
  onconfirm={confirmDelete}
>
  {#if selectedPlayer}
    <p>Are you sure you want to permanently delete player <strong>{selectedPlayer.name}</strong>?</p>
    <p class="warning-alert">
      <Icon name="warning" size={16} />
      This will also remove them from any tournament registrations they are in.
    </p>
  {/if}
</Modal>

<style>
  .player-list-section {
    display: flex;
    flex-direction: column;
    gap: 1.5rem;
    width: 100%;
  }

  .list-controls {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 1rem;
    flex-wrap: wrap;
  }

  .table-card {
    background-color: var(--bg-card);
    border-radius: var(--radius-lg);
    overflow: hidden;
  }

  .player-cell {
    display: flex;
    align-items: center;
    gap: 0.75rem;
  }

  .player-avatar {
    width: 32px;
    height: 32px;
    border-radius: 50%;
    background-color: var(--primary-alpha);
    color: var(--primary);
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: 600;
    font-size: 0.875rem;
  }

  .player-name {
    font-weight: 500;
    color: var(--text-primary);
  }

  .rating-badge {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
    padding: 0.25rem 0.5rem;
    font-weight: 600;
    border-radius: var(--radius-sm);
    font-size: 0.8125rem;
    font-variant-numeric: tabular-nums;
  }

  .country-cell {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    color: var(--text-secondary);
  }

  .actions-cell {
    display: flex;
    justify-content: flex-end;
    gap: 0.5rem;
  }

  .action-btn {
    background: transparent;
    border: none;
    cursor: pointer;
    padding: 0.375rem;
    border-radius: var(--radius-sm);
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.2s;
  }

  .action-btn.edit {
    color: var(--text-secondary);
  }
  .action-btn.edit:hover {
    background-color: var(--bg-card-secondary);
    color: var(--primary);
  }

  .action-btn.delete {
    color: var(--text-muted);
  }
  .action-btn.delete:hover {
    background-color: var(--danger-alpha);
    color: var(--danger);
  }

  .pagination {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 1rem;
    border-top: 1px solid var(--border-color);
    background-color: var(--bg-card);
    flex-wrap: wrap;
    gap: 1rem;
  }

  .pagination-info {
    font-size: 0.875rem;
    color: var(--text-secondary);
  }

  .pagination-buttons {
    display: flex;
    align-items: center;
    gap: 0.5rem;
  }

  .warning-alert {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    padding: 0.75rem;
    background-color: var(--danger-alpha);
    color: var(--danger);
    border-radius: var(--radius-md);
    font-size: 0.875rem;
    margin-top: 1rem;
  }
</style>
