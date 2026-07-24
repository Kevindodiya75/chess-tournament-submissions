<script>
	let { variant = 'primary', type = 'button', disabled = false, onclick, children } = $props();
</script>

<button {type} {disabled} class="btn {variant}" onclick={onclick}>
	{@render children()}
</button>

<style>
	.btn {
		padding: 8px 16px;
		border: none;
		border-radius: 6px;
		font-size: 0.9rem;
		font-weight: 500;
		cursor: pointer;
		transition: opacity 0.15s;
	}

	.btn:hover:not(:disabled) { opacity: 0.82; }
	.btn:disabled { opacity: 0.45; cursor: not-allowed; }

	.primary { background: #2563eb; color: #fff; }
	.danger  { background: #dc2626; color: #fff; }

	.ghost {
		background: transparent;
		color: #374151;
		border: 1px solid #d1d5db;
	}

	.ghost:hover:not(:disabled) {
		background: #f3f4f6;
		opacity: 1;
	}
</style>
