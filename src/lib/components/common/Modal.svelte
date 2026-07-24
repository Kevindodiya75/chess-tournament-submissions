<script>
	let { open = false, title = '', onclose, children } = $props();
</script>

{#if open}
	<!-- svelte-ignore a11y_click_events_have_key_events -->
	<!-- svelte-ignore a11y_no_static_element_interactions -->
	<div class="backdrop" onclick={(e) => e.target === e.currentTarget && onclose?.()}>
		<div class="box" role="dialog" aria-modal="true">
			<div class="head">
				<h2>{title}</h2>
				<button onclick={onclose}>✕</button>
			</div>
			<div class="body">
				{@render children()}
			</div>
		</div>
	</div>
{/if}

<style>
	.backdrop {
		position: fixed;
		inset: 0;
		background: rgba(0,0,0,0.4);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 100;
		padding: 16px;
	}

	.box {
		background: #fff;
		border-radius: 10px;
		width: 100%;
		max-width: 460px;
		box-shadow: 0 16px 48px rgba(0,0,0,0.18);
	}

	.head {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 14px 18px;
		border-bottom: 1px solid #e5e7eb;
	}

	.head h2 {
		margin: 0;
		font-size: 1rem;
		font-weight: 600;
	}

	.head button {
		background: none;
		border: none;
		cursor: pointer;
		color: #9ca3af;
		font-size: 1rem;
		padding: 2px 6px;
		border-radius: 4px;
		line-height: 1;
	}

	.head button:hover { color: #111; background: #f3f4f6; }

	.body { padding: 18px; }
</style>
