<script lang="ts">
	import Modal from './Modal.svelte';
	import Spinner from './Spinner.svelte';

	type Props = {
		open: boolean;
		title: string;
		message: string;
		confirmLabel?: string;
		variant?: 'danger' | 'primary';
		pending?: boolean;
		onConfirm: () => void;
		onCancel: () => void;
	};

	let {
		open,
		title,
		message,
		confirmLabel = 'Delete',
		variant = 'danger',
		pending = false,
		onConfirm,
		onCancel
	}: Props = $props();

	const confirmButtonStyles = $derived(
		variant === 'danger' ? 'bg-red-600 hover:bg-red-700' : 'bg-slate-900 hover:bg-slate-800'
	);

	// unique per instance so aria-labelledby never collides if two dialogs
	// somehow end up in the DOM at once
	const uid = $props.id();
	const titleId = `confirm-dialog-title-${uid}`;
</script>

<Modal {open} {titleId} onClose={onCancel}>
	<h2 id={titleId} class="text-base font-semibold text-slate-900">{title}</h2>
	<p class="mt-2 text-sm text-slate-500">{message}</p>

	<div class="mt-6 flex justify-end gap-2">
		<button
			onclick={onCancel}
			disabled={pending}
			class="rounded-lg px-3 py-2 text-sm font-medium text-slate-600 hover:bg-slate-100 disabled:opacity-50"
		>
			Cancel
		</button>
		<button
			onclick={onConfirm}
			disabled={pending}
			class="flex items-center gap-2 rounded-lg px-3 py-2 text-sm font-medium text-white disabled:cursor-not-allowed disabled:opacity-70 {confirmButtonStyles}"
		>
			{#if pending}
				<Spinner class="text-white" />
			{/if}
			{confirmLabel}
		</button>
	</div>
</Modal>
