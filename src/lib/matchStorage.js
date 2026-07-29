import { browser } from '$app/environment';

const STORAGE_KEY = 'chess-tournament-matches';

export function loadMatches() {
	if (!browser) return [];
	try {
		return JSON.parse(localStorage.getItem(STORAGE_KEY) ?? '[]');
	} catch (error) {
		console.error('Failed to load matches from localStorage', error);
		return [];
	}
}

export function saveMatches(matches) {
	if (!browser) return;
	try {
		localStorage.setItem(STORAGE_KEY, JSON.stringify(matches));
	} catch (error) {
		console.error('Failed to save matches to localStorage', error);
	}
}

export function generateMatchId() {
	return `${Date.now()}-${Math.floor(Math.random() * 10000)}`;
}
