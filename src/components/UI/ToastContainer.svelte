<script>
  import { toastStore } from '../../stores/toastStore.js';
  import Icon from './Icon.svelte';
  import { flip } from 'svelte/animate';
  import { fly } from 'svelte/transition';
</script>

<div class="toast-container">
  {#each $toastStore as toast (toast.id)}
    <div
      animate:flip={{ duration: 150 }}
      transition:fly={{ x: 200, duration: 200 }}
      class="toast toast-{toast.type}"
      role="alert"
    >
      <div class="toast-icon">
        {#if toast.type === 'success'}
          <Icon name="check-circle" size={18} />
        {:else if toast.type === 'error'}
          <Icon name="warning" size={18} />
        {:else if toast.type === 'warning'}
          <Icon name="warning" size={18} />
        {:else}
          <Icon name="info" size={18} />
        {/if}
      </div>
      
      <div class="toast-message">
        {toast.message}
      </div>

      <button 
        class="toast-close" 
        onclick={() => toastStore.dismiss(toast.id)} 
        aria-label="Close notification"
      >
        <Icon name="close" size={14} />
      </button>
    </div>
  {/each}
</div>

<style>
  .toast-container {
    position: fixed;
    bottom: 1.5rem;
    right: 1.5rem;
    display: flex;
    flex-direction: column;
    gap: 0.75rem;
    z-index: 2000;
    max-width: 360px;
    width: calc(100% - 3rem);
    pointer-events: none;
  }

  .toast {
    display: flex;
    align-items: flex-start;
    gap: 0.75rem;
    padding: 0.875rem 1rem;
    border-radius: var(--radius-md);
    background-color: var(--bg-card);
    border: 1px solid var(--border-color);
    box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05);
    pointer-events: auto;
    overflow: hidden;
    position: relative;
  }

  .toast-icon {
    display: flex;
    align-items: center;
    justify-content: center;
    margin-top: 0.125rem;
    flex-shrink: 0;
  }

  .toast-message {
    font-size: 0.875rem;
    font-weight: 500;
    line-height: 1.4;
    color: var(--text-primary);
    flex-grow: 1;
    word-break: break-word;
  }

  .toast-close {
    background: transparent;
    border: none;
    cursor: pointer;
    color: var(--text-muted);
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 0.125rem;
    border-radius: 50%;
    margin-top: 0.125rem;
    flex-shrink: 0;
    transition: all 0.2s;
  }

  .toast-close:hover {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
  }

  /* Types */
  .toast-success {
    border-left: 4px solid var(--success);
  }
  .toast-success .toast-icon {
    color: var(--success);
  }

  .toast-error {
    border-left: 4px solid var(--danger);
  }
  .toast-error .toast-icon {
    color: var(--danger);
  }

  .toast-warning {
    border-left: 4px solid var(--warning);
  }
  .toast-warning .toast-icon {
    color: var(--warning);
  }

  .toast-info {
    border-left: 4px solid var(--info);
  }
  .toast-info .toast-icon {
    color: var(--info);
  }
</style>
