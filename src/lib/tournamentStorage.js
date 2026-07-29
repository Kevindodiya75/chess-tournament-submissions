import { browser } from '$app/environment';

const STORAGE_KEY = 'chess-tournament-tournaments';

export function loadTournaments() {
	if (!browser) return [];
	try {
		return JSON.parse(localStorage.getItem(STORAGE_KEY) ?? '[]');
	} catch (error) {
		console.error('Failed to load tournaments from localStorage', error);
		return [];
	}
}

export function saveTournaments(tournaments) {
	if (!browser) return;
	try {
		localStorage.setItem(STORAGE_KEY, JSON.stringify(tournaments));
	} catch (error) {
		console.error('Failed to save tournaments to localStorage', error);
	}
}

export function generateTournamentId() {
	return `${Date.now()}-${Math.floor(Math.random() * 10000)}`;
}
