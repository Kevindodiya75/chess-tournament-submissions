<script>
	let { icon = '📭', message = 'Nothing here yet.' } = $props();
</script>

<div class="empty">
	<span>{icon}</span>
	<p>{message}</p>
</div>

<style>
	.empty {
		text-align: center;
		padding: 48px 16px;
		color: #9ca3af;
	}

	.empty span { font-size: 2.2rem; display: block; margin-bottom: 10px; }
	.empty p    { margin: 0; font-size: 0.9rem; }
</style>
