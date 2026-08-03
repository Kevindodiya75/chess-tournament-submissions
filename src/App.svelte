<script>
  import { onMount } from 'svelte';
  let ready = false;
  onMount(async () => {
    ready = true;
  });
</script>

<main>
  <h1>Chess Tournament Manager</h1>
  {#if ready}
    <p>Loading application...</p>
  {/if}
</main>

<style>
  main {
    max-width: 960px;
    margin: 0 auto;
    padding: 1rem;
  }
  h1 {
    text-align: center;
    margin-bottom: 1.5rem;
  }
</style>
