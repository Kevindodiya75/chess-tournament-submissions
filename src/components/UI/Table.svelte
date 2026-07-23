<script>
  import Icon from './Icon.svelte';

  // Svelte 5 runes
  let {
    headers = [], // [{ key, label, sortable }]
    sortKey = $bindable(''),
    sortDirection = $bindable('asc'),
    onsort = null,
    children
  } = $props();

  function handleSort(key, sortable) {
    if (!sortable) return;
    if (sortKey === key) {
      sortDirection = sortDirection === 'asc' ? 'desc' : 'asc';
    } else {
      sortKey = key;
      sortDirection = 'asc';
    }
    if (onsort) {
      onsort({ key: sortKey, direction: sortDirection });
    }
  }
</script>

<div class="table-outer">
  <table class="custom-table">
    <thead>
      <tr>
        {#each headers as header}
          <th 
            class={header.sortable ? 'sortable' : ''} 
            onclick={() => handleSort(header.key, header.sortable)}
            style="width: {header.width || 'auto'}; text-align: {header.align || 'left'};"
          >
            <span class="header-content">
              {header.label}
              {#if header.sortable}
                {#if sortKey === header.key}
                  <span class="sort-icon active">
                    <Icon name={sortDirection === 'asc' ? 'chevron-up' : 'chevron-down'} size={14} />
                  </span>
                {:else}
                  <span class="sort-icon">
                    <Icon name="chevron-down" size={14} />
                  </span>
                {/if}
              {/if}
            </span>
          </th>
        {/each}
      </tr>
    </thead>
    <tbody>
      {@render children?.()}
    </tbody>
  </table>
</div>

<style>
  .table-outer {
    width: 100%;
    overflow-x: auto;
    border: 1px solid var(--border-color);
    border-radius: var(--radius-lg);
    background-color: var(--bg-card);
  }

  .custom-table {
    width: 100%;
    border-collapse: collapse;
    text-align: left;
    font-size: 0.9375rem;
    color: var(--text-primary);
  }

  th {
    padding: 0.875rem 1rem;
    font-weight: 600;
    font-size: 0.8125rem;
    text-transform: uppercase;
    letter-spacing: 0.05em;
    color: var(--text-secondary);
    background-color: var(--bg-card-secondary);
    border-bottom: 1px solid var(--border-color);
    user-select: none;
  }

  th.sortable {
    cursor: pointer;
  }

  th.sortable:hover {
    color: var(--text-primary);
    background-color: var(--bg-card-hover);
  }

  .header-content {
    display: inline-flex;
    align-items: center;
    gap: 0.25rem;
  }

  .sort-icon {
    opacity: 0;
    transition: opacity 0.2s, transform 0.2s;
    color: var(--text-muted);
  }

  th.sortable:hover .sort-icon {
    opacity: 0.5;
  }

  .sort-icon.active {
    opacity: 1;
    color: var(--primary);
  }

  /* Note: Table rows <tr> and cells <td> will be styled globally inside app.css for clean markup */
</style>
