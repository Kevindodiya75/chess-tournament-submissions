<script>
  import Modal from '../UI/Modal.svelte';
  import Input from '../UI/Input.svelte';
  import { tournamentStore } from '../../stores/tournamentStore.js';

  // Svelte 5 runes
  let { 
    show = $bindable(false), 
    tournament = null 
  } = $props();

  // Local state for form fields
  let name = $state('');
  let location = $state('');
  let date = $state('');
  let maxPlayers = $state(16);

  // Sync state when modal is opened or tournament is set for editing
  $effect(() => {
    if (show) {
      name = tournament ? tournament.name : '';
      location = tournament ? tournament.location : '';
      date = tournament ? tournament.date : '';
      maxPlayers = tournament ? tournament.maxPlayers : 16;
    }
  });

  function handleSubmit() {
    let success = false;

    if (tournament) {
      success = tournamentStore.updateTournament(tournament.id, { name, location, date, maxPlayers });
    } else {
      success = tournamentStore.createTournament({ name, location, date, maxPlayers });
    }

    if (success) {
      show = false; // Close modal on successful save
    }
  }
</script>

<Modal
  bind:show={show}
  title={tournament ? 'Edit Tournament' : 'Create Tournament'}
  confirmText={tournament ? 'Save Changes' : 'Create Tournament'}
  onconfirm={handleSubmit}
>
  <form onsubmit={e => e.preventDefault()}>
    <Input 
      label="Tournament Name" 
      bind:value={name} 
      placeholder="e.g. Candidates Tournament 2026" 
      required 
    />
    
    <Input 
      label="Location" 
      bind:value={location} 
      placeholder="e.g. Toronto, Canada" 
      required 
    />
    
    <div class="form-grid">
      <Input 
        label="Start Date" 
        type="date" 
        bind:value={date} 
        required 
      />
      
      <Input 
        label="Maximum Players" 
        type="number" 
        bind:value={maxPlayers} 
        placeholder="e.g. 16" 
        min="2" 
        required 
      />
    </div>
  </form>
</Modal>
