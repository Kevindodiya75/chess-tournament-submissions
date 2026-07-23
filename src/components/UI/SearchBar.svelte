<script>
  import Icon from './Icon.svelte';

  // Svelte 5 runes
  let {
    value = $bindable(''),
    placeholder = 'Search...',
    class: className = ''
  } = $props();

  function clearSearch() {
    value = '';
  }
</script>

<div class="search-bar {className}">
  <span class="search-icon">
    <Icon name="search" size={16} />
  </span>
  <input
    type="text"
    {placeholder}
    bind:value={value}
    class="search-input"
  />
  {#if value}
    <button class="clear-button" onclick={clearSearch} aria-label="Clear search">
      <Icon name="close" size={14} />
    </button>
  {/if}
</div>

<style>
  .search-bar {
    position: relative;
    display: flex;
    align-items: center;
    width: 100%;
    max-width: 320px;
  }

  .search-icon {
    position: absolute;
    left: 0.875rem;
    color: var(--text-muted);
    display: flex;
    align-items: center;
    pointer-events: none;
  }

  .search-input {
    width: 100%;
    padding: 0.5rem 2.25rem 0.5rem 2.5rem;
    font-family: inherit;
    font-size: 0.9375rem;
    background-color: var(--bg-card);
    color: var(--text-primary);
    border: 1px solid var(--border-color);
    border-radius: var(--radius-md);
    transition: all 0.2s;
  }

  .search-input:focus {
    outline: none;
    border-color: var(--primary);
    box-shadow: 0 0 0 3px var(--primary-alpha);
    background-color: var(--bg-card-hover);
  }

  .clear-button {
    position: absolute;
    right: 0.75rem;
    background: transparent;
    border: none;
    cursor: pointer;
    color: var(--text-muted);
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 0.25rem;
    border-radius: 50%;
    transition: all 0.2s;
  }

  .clear-button:hover {
    background-color: var(--bg-card-secondary);
    color: var(--text-primary);
  }
</style>
