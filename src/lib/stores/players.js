import { persisted } from '$lib/utils/persisted.js';
import { makeId } from '$lib/utils/id.js';

export const players = persisted('ctm.players', []);

export function addPlayer({ name, age, country, rating }) {
	players.update((list) => [
		...list,
		{
			id: makeId('player'),
			name: name.trim(),
			age: Number(age),
			country: country.trim(),
			rating: Number(rating),
			createdAt: new Date().toISOString()
		}
	]);
}

export function updatePlayer(id, changes) {
	players.update((list) =>
		list.map((player) =>
			player.id === id
				? {
						...player,
						...changes,
						age: changes.age !== undefined ? Number(changes.age) : player.age,
						rating: changes.rating !== undefined ? Number(changes.rating) : player.rating
					}
				: player
		)
	);
}

export function removePlayer(id) {
	players.update((list) => list.filter((player) => player.id !== id));
}

export function isNameTaken(name, ignoreId = null) {
	let taken = false;
	players.subscribe((list) => {
		taken = list.some(
			(player) => player.id !== ignoreId && player.name.trim().toLowerCase() === name.trim().toLowerCase()
		);
	})();
	return taken;
}
