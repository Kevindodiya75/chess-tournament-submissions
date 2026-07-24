import { writable } from 'svelte/store';

const STORAGE_KEY = 'ct_players';

function getSaved() {
	try {
		return JSON.parse(localStorage.getItem(STORAGE_KEY)) || [];
	} catch {
		return [];
	}
}

function save(data) {
	localStorage.setItem(STORAGE_KEY, JSON.stringify(data));
	return data;
}

function createStore() {
	const { subscribe, update } = writable(getSaved());

	return {
		subscribe,

		add(name, rating = 1200) {
			update(list => save([...list, {
				id: crypto.randomUUID(),
				name: name.trim(),
				rating: +rating,
				createdAt: new Date().toISOString()
			}]));
		},

		edit(id, fields) {
			update(list => save(list.map(p => p.id === id ? { ...p, ...fields } : p)));
		},

		remove(id) {
			update(list => save(list.filter(p => p.id !== id)));
		},

		find(id) {
			let result = null;
			const unsub = this.subscribe(list => { result = list.find(p => p.id === id) ?? null; });
			unsub();
			return result;
		}
	};
}

export const players = createStore();
