<script>
  // Svelte 5 runes
  let {
    class: className = '',
    children
  } = $props();
</script>

<div class="card {className}">
  {@render children?.()}
</div>

<style>
  .card {
    background-color: var(--bg-card);
    border: 1px solid var(--border-color);
    border-radius: var(--radius-lg);
    box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05), 0 1px 2px rgba(0, 0, 0, 0.03);
    padding: 1.5rem;
    display: flex;
    flex-direction: column;
    box-sizing: border-box;
    transition: transform 0.2s, box-shadow 0.2s;
  }
</style>
