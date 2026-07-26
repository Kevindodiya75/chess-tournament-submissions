<script lang="ts">
	type Props = {
		label: string;
		value: number;
	};

	let { label, value }: Props = $props();
</script>

<div class="rounded-xl bg-white p-5 shadow-sm">
	<p class="text-sm text-slate-500">{label}</p>
	<p class="mt-1 text-2xl font-semibold text-slate-900">{value}</p>
</div>
