<script>
  // Svelte 5 runes
  let {
    variant = 'info', // 'success' | 'warning' | 'danger' | 'info' | 'neutral'
    class: className = '',
    children
  } = $props();
</script>

<span class="badge badge-{variant} {className}">
  {@render children?.()}
</span>

<style>
  .badge {
    display: inline-flex;
    align-items: center;
    padding: 0.25rem 0.625rem;
    font-size: 0.75rem;
    font-weight: 600;
    line-height: 1;
    border-radius: 9999px;
    text-transform: capitalize;
    white-space: nowrap;
    border: 1px solid transparent;
  }

  .badge-success {
    background-color: var(--success-alpha);
    color: var(--success);
    border-color: var(--success-border);
  }

  .badge-warning {
    background-color: var(--warning-alpha);
    color: var(--warning);
    border-color: var(--warning-border);
  }

  .badge-danger {
    background-color: var(--danger-alpha);
    color: var(--danger);
    border-color: var(--danger-border);
  }

  .badge-info {
    background-color: var(--info-alpha);
    color: var(--info);
    border-color: var(--info-border);
  }

  .badge-neutral {
    background-color: var(--bg-card-secondary);
    color: var(--text-secondary);
    border-color: var(--border-color);
  }
</style>
