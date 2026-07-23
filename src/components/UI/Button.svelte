<script>
  import Loader from './Loader.svelte';

  // Svelte 5 runes for component properties
  let {
    type = 'button',
    variant = 'primary',
    size = 'md',
    disabled = false,
    loading = false,
    onclick = null,
    class: className = '',
    children
  } = $props();
</script>

<button
  {type}
  class="btn btn-{variant} btn-{size} {loading ? 'btn-loading' : ''} {className}"
  disabled={disabled || loading}
  {onclick}
>
  {#if loading}
    <span class="btn-spinner"><Loader size="xs" /></span>
  {/if}
  <span class="btn-content">
    {@render children?.()}
  </span>
</button>

<style>
  .btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    font-family: inherit;
    font-weight: 500;
    border-radius: var(--radius-md);
    border: 1px solid transparent;
    cursor: pointer;
    transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
    white-space: nowrap;
    position: relative;
  }

  .btn:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }

  /* Sizes */
  .btn-sm {
    padding: 0.375rem 0.75rem;
    font-size: 0.875rem;
  }

  .btn-md {
    padding: 0.5rem 1rem;
    font-size: 0.9375rem;
  }

  .btn-lg {
    padding: 0.75rem 1.5rem;
    font-size: 1rem;
  }

  /* Variants */
  .btn-primary {
    background-color: var(--primary);
    color: var(--primary-contrast);
  }
  .btn-primary:hover:not(:disabled) {
    background-color: var(--primary-hover);
    box-shadow: 0 4px 12px var(--primary-shadow);
  }

  .btn-secondary {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
    border-color: var(--border-color);
  }
  .btn-secondary:hover:not(:disabled) {
    background-color: var(--bg-card-hover);
    border-color: var(--border-color-hover);
  }

  .btn-danger {
    background-color: var(--danger);
    color: #fff;
  }
  .btn-danger:hover:not(:disabled) {
    background-color: var(--danger-hover);
    box-shadow: 0 4px 12px var(--danger-shadow);
  }

  .btn-outline {
    background-color: transparent;
    color: var(--primary);
    border-color: var(--primary);
  }
  .btn-outline:hover:not(:disabled) {
    background-color: var(--primary-alpha);
  }

  /* Loading State */
  .btn-loading {
    color: transparent !important;
  }
  .btn-spinner {
    position: absolute;
    display: flex;
    align-items: center;
    justify-content: center;
    left: 50%;
    top: 50%;
    transform: translate(-50%, -50%);
    color: currentColor;
  }
  .btn-content {
    display: flex;
    align-items: center;
    gap: 0.5rem;
  }
</style>
