import { writable } from 'svelte/store';
import { browser } from '$app/environment';

// Wraps a normal writable store and keeps it in sync with localStorage.
// Falls back to the given default on the server or if localStorage is empty/corrupt.
export function persisted(key, initialValue) {
	let startingValue = initialValue;

	if (browser) {
		const stored = localStorage.getItem(key);
		if (stored) {
			try {
				startingValue = JSON.parse(stored);
			} catch (err) {
				console.warn(`Could not parse stored value for "${key}", using default.`, err);
			}
		}
	}

	const store = writable(startingValue);

	if (browser) {
		store.subscribe((value) => {
			localStorage.setItem(key, JSON.stringify(value));
		});
	}

	return store;
}
