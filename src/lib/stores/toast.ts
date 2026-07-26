import { writable } from 'svelte/store';

export type ToastVariant = 'success' | 'error' | 'info';

export type Toast = {
	id: number;
	message: string;
	variant: ToastVariant;
};

const DEFAULT_DURATION_MS = 4000;

function createToastStore() {
	const { subscribe, update } = writable<Toast[]>([]);
	let nextId = 1;

	function push(message: string, variant: ToastVariant = 'info', duration = DEFAULT_DURATION_MS) {
		const id = nextId++;
		update((toasts) => [...toasts, { id, message, variant }]);

		setTimeout(() => dismiss(id), duration);
	}

	function dismiss(id: number) {
		update((toasts) => toasts.filter((t) => t.id !== id));
	}

	return {
		subscribe,
		success: (message: string) => push(message, 'success'),
		error: (message: string) => push(message, 'error'),
		info: (message: string) => push(message, 'info'),
		dismiss
	};
}

export const toast = createToastStore();
