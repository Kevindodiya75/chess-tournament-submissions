<script lang="ts">
	type Props = {
		status: string;
	};

	let { status }: Props = $props();

	const styles: Record<string, string> = {
		DRAFT: 'bg-slate-100 text-slate-600',
		IN_PROGRESS: 'bg-amber-100 text-amber-700',
		COMPLETED: 'bg-emerald-100 text-emerald-700'
	};
</script>

<span class="rounded-full px-2 py-0.5 text-xs font-medium {styles[status] ?? 'bg-slate-100 text-slate-600'}">
	{status}
</span>
