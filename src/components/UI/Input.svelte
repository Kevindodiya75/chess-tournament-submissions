<script>
  // Svelte 5 runes for component properties and bindings
  let {
    value = $bindable(),
    type = 'text',
    id = crypto.randomUUID(),
    label = '',
    placeholder = '',
    error = '',
    required = false,
    disabled = false,
    min = null,
    max = null,
    step = null,
    class: className = ''
  } = $props();
</script>

<div class="form-group {className} {error ? 'has-error' : ''}">
  {#if label}
    <label for={id} class="form-label">
      {label}
      {#if required}
        <span class="required-indicator">*</span>
      {/if}
    </label>
  {/if}
  
  <div class="input-wrapper">
    <input
      {id}
      {type}
      {placeholder}
      {required}
      {disabled}
      {min}
      {max}
      {step}
      bind:value={value}
      class="form-control"
    />
  </div>

  {#if error}
    <p class="error-text">{error}</p>
  {/if}
</div>

<style>
  .form-group {
    display: flex;
    flex-direction: column;
    gap: 0.375rem;
    margin-bottom: 1.25rem;
    width: 100%;
  }

  .form-label {
    font-size: 0.875rem;
    font-weight: 500;
    color: var(--text-secondary);
    display: inline-flex;
    align-items: center;
  }

  .required-indicator {
    color: var(--danger);
    margin-left: 0.25rem;
  }

  .input-wrapper {
    position: relative;
    width: 100%;
  }

  .form-control {
    width: 100%;
    padding: 0.625rem 0.875rem;
    font-family: inherit;
    font-size: 0.9375rem;
    background-color: var(--bg-card);
    color: var(--text-primary);
    border: 1px solid var(--border-color);
    border-radius: var(--radius-md);
    transition: all 0.2s ease-in-out;
    box-sizing: border-box;
  }

  .form-control:focus {
    outline: none;
    border-color: var(--primary);
    box-shadow: 0 0 0 3px var(--primary-alpha);
    background-color: var(--bg-card-hover);
  }

  .form-control:disabled {
    background-color: var(--bg-card-secondary);
    color: var(--text-muted);
    cursor: not-allowed;
    border-color: var(--border-color);
  }

  /* Error state */
  .has-error .form-control {
    border-color: var(--danger);
  }

  .has-error .form-control:focus {
    box-shadow: 0 0 0 3px var(--danger-alpha);
  }

  .error-text {
    font-size: 0.78125rem;
    color: var(--danger);
    margin: 0;
  }
</style>
