<script>
  import Modal from '../UI/Modal.svelte';
  import Input from '../UI/Input.svelte';
  import { playerStore } from '../../stores/playerStore.js';

  // Svelte 5 runes
  let { 
    show = $bindable(false), 
    player = null 
  } = $props();

  // Local state for form fields
  let name = $state('');
  let age = $state('');
  let rating = $state('');
  let country = $state('');

  // Sync state when modal is opened or player is set for editing
  $effect(() => {
    if (show) {
      name = player ? player.name : '';
      age = player ? player.age : '';
      rating = player ? player.rating : '';
      country = player ? player.country : '';
    }
  });

  function handleSubmit() {
    let success = false;
    
    if (player) {
      success = playerStore.updatePlayer(player.id, { name, age, rating, country });
    } else {
      success = playerStore.addPlayer({ name, age, rating, country });
    }

    if (success) {
      show = false; // Close modal on successful operation
    }
  }
</script>

<Modal
  bind:show={show}
  title={player ? 'Edit Player' : 'Add New Player'}
  confirmText={player ? 'Save Changes' : 'Add Player'}
  onconfirm={handleSubmit}
>
  <form onsubmit={e => e.preventDefault()}>
    <Input 
      label="Full Name" 
      bind:value={name} 
      placeholder="e.g. Magnus Carlsen" 
      required 
    />
    
    <div class="form-grid">
      <Input 
        label="Age" 
        type="number" 
        bind:value={age} 
        placeholder="e.g. 33" 
        min="1" 
        max="150" 
        required 
      />
      
      <Input 
        label="ELO Rating" 
        type="number" 
        bind:value={rating} 
        placeholder="e.g. 2850" 
        min="0" 
        required 
      />
    </div>
    
    <Input 
      label="Country" 
      bind:value={country} 
      placeholder="e.g. Norway" 
      required 
    />
  </form>
</Modal>
