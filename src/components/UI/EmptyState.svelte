<script>
  import Button from './Button.svelte';
  import Icon from './Icon.svelte';

  // Svelte 5 runes
  let {
    title = 'No records found',
    description = 'Get started by adding a new record to the list.',
    icon = 'info',
    actionText = '',
    actionCallback = null
  } = $props();
</script>

<div class="empty-state">
  <div class="icon-container">
    <Icon name={icon} size={40} class="empty-icon" />
  </div>
  <h3 class="empty-title">{title}</h3>
  <p class="empty-desc">{description}</p>
  {#if actionText && actionCallback}
    <div class="action-container">
      <Button onclick={actionCallback}>
        <Icon name="plus" size={16} />
        {actionText}
      </Button>
    </div>
  {/if}
</div>

<style>
  .empty-state {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 3rem 1.5rem;
    text-align: center;
    background-color: var(--bg-card);
    border: 1.5px dashed var(--border-color);
    border-radius: var(--radius-lg);
    max-width: 460px;
    margin: 2rem auto;
    box-sizing: border-box;
  }

  .icon-container {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 72px;
    height: 72px;
    border-radius: 50%;
    background-color: var(--bg-card-secondary);
    color: var(--text-secondary);
    margin-bottom: 1.25rem;
  }

  :global(.empty-icon) {
    opacity: 0.7;
  }

  .empty-title {
    margin: 0 0 0.5rem 0;
    font-size: 1.125rem;
    font-weight: 600;
    color: var(--text-primary);
  }

  .empty-desc {
    margin: 0 0 1.25rem 0;
    font-size: 0.875rem;
    color: var(--text-secondary);
    line-height: 1.45;
  }

  .action-container {
    display: flex;
    justify-content: center;
  }
</style>
