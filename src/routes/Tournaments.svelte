<script>
  import { tournamentStore } from '../stores/tournamentStore.js';
  import { matchStore } from '../stores/matchStore.js';
  import { globalSearchStore } from '../stores/routeStore.js';
  import TournamentCard from '../components/Tournament/TournamentCard.svelte';
  import TournamentForm from '../components/Tournament/TournamentForm.svelte';
  import TournamentDetails from '../components/Tournament/TournamentDetails.svelte';
  import TournamentPlayerManager from '../components/Tournament/TournamentPlayerManager.svelte';
  import SearchBar from '../components/UI/SearchBar.svelte';
  import Button from '../components/UI/Button.svelte';
  import Icon from '../components/UI/Icon.svelte';
  import Modal from '../components/UI/Modal.svelte';
  import EmptyState from '../components/UI/EmptyState.svelte';

  // Filters
  let localSearch = $state('');

  // Modals state
  let showCreateModal = $state(false);
  let showDetailsModal = $state(false);
  let showRosterModal = $state(false);
  let showDeleteConfirm = $state(false);
  
  // Selected entities
  let selectedTournament = $state(null);

  // Combine local and global searches
  let activeSearch = $derived(($globalSearchStore || localSearch).trim().toLowerCase());

  // Get tournaments list with dynamic derived statuses
  let tournamentsWithStatus = $derived(
    tournamentStore.getTournamentsWithStatus($matchStore)
  );

  // Filtered tournaments list
  let filteredTournaments = $derived.by(() => {
    let result = [...tournamentsWithStatus];
    if (activeSearch) {
      result = result.filter(t => 
        t.name.toLowerCase().includes(activeSearch) || 
        t.location.toLowerCase().includes(activeSearch)
      );
    }
    // Sort: Date descending (most recent first)
    result.sort((a, b) => b.date.localeCompare(a.date));
    return result;
  });

  // Action Handlers
  function triggerCreate() {
    selectedTournament = null;
    showCreateModal = true;
  }

  function triggerEdit(tournament) {
    selectedTournament = tournament;
    showCreateModal = true;
  }

  function triggerDelete(tournament) {
    selectedTournament = tournament;
    showDeleteConfirm = true;
  }

  function confirmDelete() {
    if (selectedTournament) {
      const id = selectedTournament.id;
      // Step 1: Delete matches associated with tournament
      matchStore.deleteTournamentMatches(id);
      // Step 2: Delete tournament itself
      tournamentStore.deleteTournament(id);
      
      showDeleteConfirm = false;
      selectedTournament = null;
    }
  }

  function triggerRoster(tournament) {
    selectedTournament = tournament;
    showRosterModal = true;
  }

  function triggerDetails(tournament) {
    selectedTournament = tournament;
    showDetailsModal = true;
  }
</script>

<div class="tournaments-page">
  <div class="flex-row-between">
    <div class="page-header">
      <h1 class="page-title">Tournaments</h1>
      <p class="page-subtitle">Schedule events, register player rosters, generate pairings, and track active matches.</p>
    </div>
    
    <Button onclick={triggerCreate}>
      <Icon name="plus" size={16} />
      Create Tournament
    </Button>
  </div>

  <!-- Filters Area -->
  <div class="filters-panel">
    <SearchBar bind:value={localSearch} placeholder="Search tournaments by name or location..." />
  </div>

  <!-- Grid Layout -->
  {#if filteredTournaments.length === 0}
    <EmptyState 
      title={activeSearch ? "No matching tournaments" : "No tournaments scheduled"}
      description={activeSearch ? "Try searching for another keyword or check the spelling." : "Add your first chess tournament to start pairing players and recording standings."}
      icon="tournaments"
      actionText={activeSearch ? "" : "Create Tournament"}
      actionCallback={activeSearch ? null : triggerCreate}
    />
  {:else}
    <div class="tournaments-grid">
      {#each filteredTournaments as tournament (tournament.id)}
        <div class="grid-item">
          <TournamentCard 
            {tournament}
            onedit={() => triggerEdit(tournament)}
            ondelete={() => triggerDelete(tournament)}
            onmanageplayers={() => triggerRoster(tournament)}
            ondetails={() => triggerDetails(tournament)}
          />
        </div>
      {/each}
    </div>
  {/if}
</div>

<!-- Forms & Modals -->
<TournamentForm bind:show={showCreateModal} tournament={selectedTournament} />

<TournamentPlayerManager bind:show={showRosterModal} tournament={selectedTournament} />

<TournamentDetails bind:show={showDetailsModal} tournament={selectedTournament} />

<Modal
  bind:show={showDeleteConfirm}
  title="Confirm Tournament Deletion"
  confirmText="Delete"
  cancelText="Cancel"
  isDanger={true}
  onconfirm={confirmDelete}
>
  {#if selectedTournament}
    <p>Are you sure you want to delete tournament <strong>{selectedTournament.name}</strong>?</p>
    <p class="warning-alert">
      <Icon name="warning" size={16} />
      This will also permanently clear all match history and pairings generated for this tournament.
    </p>
  {/if}
</Modal>

<style>
  .tournaments-page {
    width: 100%;
    display: flex;
    flex-direction: column;
  }

  .filters-panel {
    margin-bottom: 1.5rem;
    display: flex;
    align-items: center;
  }

  .tournaments-grid {
    display: grid;
    grid-template-columns: 1fr;
    gap: 1.5rem;
  }

  @media (min-width: 640px) {
    .tournaments-grid {
      grid-template-columns: repeat(2, 1fr);
    }
  }

  @media (min-width: 1024px) {
    .tournaments-grid {
      grid-template-columns: repeat(3, 1fr);
    }
  }

  .grid-item {
    height: 100%;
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
