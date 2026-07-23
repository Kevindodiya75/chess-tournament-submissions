<script>
  // Svelte 5 runes for component properties
  let { size = 'md', color = 'currentColor', class: className = '' } = $props();
</script>

<div class="spinner spinner-{size} {className}" style="color: {color};"></div>

<style>
  .spinner {
    display: inline-block;
    border: 2px solid rgba(0, 0, 0, 0.1);
    border-radius: 50%;
    border-top-color: currentColor;
    animation: spin 0.8s linear infinite;
  }

  /* Sizes */
  .spinner-xs {
    width: 12px;
    height: 12px;
    border-width: 1.5px;
  }

  .spinner-sm {
    width: 18px;
    height: 18px;
    border-width: 2px;
  }

  .spinner-md {
    width: 32px;
    height: 32px;
    border-width: 3px;
  }

  .spinner-lg {
    width: 48px;
    height: 48px;
    border-width: 4px;
  }

  @keyframes spin {
    to {
      transform: rotate(360deg);
    }
  }
</style>
