<script>
	let { status } = $props();
</script>

<span class="badge {status}">
	{status}
</span>

<style>
	.badge {
		display: inline-block;
		padding: 2px 10px;
		border-radius: 999px;
		font-size: 0.72rem;
		font-weight: 700;
		text-transform: uppercase;
		letter-spacing: 0.05em;
	}

	.pending   { background: #fef3c7; color: #92400e; }
	.active    { background: #d1fae5; color: #065f46; }
	.completed { background: #e0e7ff; color: #3730a3; }
</style>
