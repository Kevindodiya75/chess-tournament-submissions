import { writable } from 'svelte/store';

const KEY = 'ct_tournaments';

const load = () => {
	try { return JSON.parse(localStorage.getItem(KEY)) || []; }
	catch { return []; }
};

const save = (data) => {
	localStorage.setItem(KEY, JSON.stringify(data));
	return data;
};

function createStore() {
	const { subscribe, update } = writable(load());

	return {
		subscribe,

		add(name) {
			update(list => save([...list, {
				id: crypto.randomUUID(),
				name: name.trim(),
				status: 'pending',
				playerIds: [],
				createdAt: new Date().toISOString()
			}]));
		},

		rename(id, name) {
			update(list => save(list.map(t => t.id === id ? { ...t, name: name.trim() } : t)));
		},

		setStatus(id, status) {
			update(list => save(list.map(t => t.id === id ? { ...t, status } : t)));
		},

		addPlayer(tId, pId) {
			update(list => save(list.map(t => {
				if (t.id !== tId || t.playerIds.includes(pId)) return t;
				return { ...t, playerIds: [...t.playerIds, pId] };
			})));
		},

		removePlayer(tId, pId) {
			update(list => save(list.map(t =>
				t.id === tId ? { ...t, playerIds: t.playerIds.filter(id => id !== pId) } : t
			)));
		},

		remove(id) {
			update(list => save(list.filter(t => t.id !== id)));
		},

		find(id) {
			let result = null;
			const unsub = this.subscribe(list => { result = list.find(t => t.id === id) ?? null; });
			unsub();
			return result;
		}
	};
}

export const tournaments = createStore();
