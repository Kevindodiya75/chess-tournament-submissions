import { browser } from '$app/environment';

const STORAGE_KEY = 'chess-tournament-players';

export function loadPlayers() {
	if (!browser) return [];
	try {
		return JSON.parse(localStorage.getItem(STORAGE_KEY) ?? '[]');
	} catch (error) {
		console.error('Failed to load players from localStorage', error);
		return [];
	}
}

export function savePlayers(players) {
	if (!browser) return;
	try {
		localStorage.setItem(STORAGE_KEY, JSON.stringify(players));
	} catch (error) {
		console.error('Failed to save players to localStorage', error);
	}
}

export function generatePlayerId() {
	return `${Date.now()}-${Math.floor(Math.random() * 10000)}`;
}
