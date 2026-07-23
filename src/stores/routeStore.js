import { writable } from 'svelte/store';
import { db } from '../utils/database.js';

// Route selection: 'dashboard' | 'players' | 'tournaments' | 'matches' | 'rankings'
export const routeStore = writable('dashboard');

// Global search state across players, tournaments, matches
export const globalSearchStore = writable('');

// Theme state: 'light' | 'dark'
const initialTheme = db.get('theme') || 'light';
export const themeStore = writable(initialTheme);

// Synchronize theme changes to classList and database
themeStore.subscribe(theme => {
  db.save('theme', theme);
  
  if (typeof document !== 'undefined') {
    const root = document.documentElement;
    if (theme === 'dark') {
      root.classList.add('dark');
      root.setAttribute('data-theme', 'dark');
    } else {
      root.classList.remove('dark');
      root.setAttribute('data-theme', 'light');
    }
  }
});

/**
 * Helper to toggle between light and dark themes
 */
export function toggleTheme() {
  themeStore.update(current => current === 'light' ? 'dark' : 'light');
}
