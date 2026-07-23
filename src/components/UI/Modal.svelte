<script>
  import Button from './Button.svelte';
  import Icon from './Icon.svelte';
  import { fade, fly } from 'svelte/transition';

  // Svelte 5 runes
  let {
    show = $bindable(false),
    title = '',
    confirmText = 'Confirm',
    cancelText = 'Cancel',
    isDanger = false,
    showFooter = true,
    onconfirm = null,
    onclose = null,
    children
  } = $props();

  function close() {
    show = false;
    if (onclose) onclose();
  }

  function confirm() {
    if (onconfirm) {
      onconfirm();
    }
  }

  // Escape key handler
  function handleKeydown(event) {
    if (event.key === 'Escape' && show) {
      close();
    }
  }
</script>

<svelte:window onkeydown={handleKeydown} />

{#if show}
  <!-- Backdrop -->
  <div 
    class="modal-backdrop" 
    transition:fade={{ duration: 150 }} 
    onclick={close}
    role="presentation"
  >
    <!-- Modal Dialog -->
    <!-- svelte-ignore a11y_click_events_have_key_events -->
    <!-- svelte-ignore a11y_no_static_element_interactions -->
    <!-- svelte-ignore a11y_interactive_supports_focus -->
    <div 
      class="modal-container" 
      transition:fly={{ y: 15, duration: 200 }} 
      onclick={e => e.stopPropagation()}
      role="dialog"
      aria-modal="true"
    >
      <!-- Header -->
      <div class="modal-header">
        <h3 class="modal-title">{title}</h3>
        <button class="modal-close" onclick={close} aria-label="Close modal">
          <Icon name="close" size={20} />
        </button>
      </div>

      <!-- Body -->
      <div class="modal-body">
        {@render children?.()}
      </div>

      <!-- Footer -->
      {#if showFooter}
        <div class="modal-footer">
          <Button variant="secondary" onclick={close}>
            {cancelText}
          </Button>
          <Button 
            variant={isDanger ? 'danger' : 'primary'} 
            onclick={confirm}
          >
            {confirmText}
          </Button>
        </div>
      {/if}
    </div>
  </div>
{/if}

<style>
  .modal-backdrop {
    position: fixed;
    top: 0;
    left: 0;
    width: 100vw;
    height: 100vh;
    background-color: rgba(15, 23, 42, 0.45);
    backdrop-filter: blur(4px);
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 1000;
    padding: 1rem;
    box-sizing: border-box;
  }

  .modal-container {
    background-color: var(--bg-card);
    border: 1px solid var(--border-color);
    border-radius: var(--radius-lg);
    width: 100%;
    max-width: 500px;
    box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
    display: flex;
    flex-direction: column;
    overflow: hidden;
    animation: zoom 0.2s ease-out;
  }

  .modal-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 1.25rem 1.5rem;
    border-bottom: 1px solid var(--border-color);
  }

  .modal-title {
    margin: 0;
    font-size: 1.125rem;
    font-weight: 600;
    color: var(--text-primary);
  }

  .modal-close {
    background: transparent;
    border: none;
    cursor: pointer;
    color: var(--text-secondary);
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 0.25rem;
    border-radius: 50%;
    transition: all 0.2s;
  }

  .modal-close:hover {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
  }

  .modal-body {
    padding: 1.5rem;
    overflow-y: auto;
    max-height: 70vh;
    color: var(--text-primary);
    font-size: 0.9375rem;
    line-height: 1.5;
  }

  .modal-footer {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: 0.75rem;
    padding: 1.25rem 1.5rem;
    border-top: 1px solid var(--border-color);
    background-color: var(--bg-card-secondary);
  }
</style>
