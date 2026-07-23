import { writable, get } from 'svelte/store';
import { db } from '../utils/database.js';
import { toastStore } from './toastStore.js';

// Retrieve initial players from DB
const initialPlayers = db.get('players') || [];
const { subscribe, set, update } = writable(initialPlayers);

export const playerStore = {
  subscribe,

  /**
   * Add a new player with validation.
   * @param {Object} playerInput 
   * @param {string} playerInput.name
   * @param {number} playerInput.age
   * @param {number} playerInput.rating
   * @param {string} playerInput.country
   * @returns {boolean} True if player added successfully, false otherwise
   */
  addPlayer(playerInput) {
    const players = get(this);
    
    // Validation
    const cleanName = (playerInput.name || '').trim();
    const cleanCountry = (playerInput.country || '').trim();
    const age = Number(playerInput.age);
    const rating = Number(playerInput.rating);

    if (!cleanName) {
      toastStore.error('Player name is required.');
      return false;
    }
    if (players.some(p => p.name.toLowerCase() === cleanName.toLowerCase())) {
      toastStore.error(`A player named "${cleanName}" already exists.`);
      return false;
    }
    if (isNaN(age) || age <= 0) {
      toastStore.error('Age must be a positive number.');
      return false;
    }
    if (isNaN(rating) || rating < 0) {
      toastStore.error('Rating must be a non-negative number.');
      return false;
    }
    if (!cleanCountry) {
      toastStore.error('Country is required.');
      return false;
    }

    const newPlayer = {
      id: crypto.randomUUID(),
      name: cleanName,
      age,
      rating,
      country: cleanCountry
    };

    const updatedPlayers = [...players, newPlayer];
    
    // Save to DB
    const success = db.save('players', updatedPlayers);
    if (!success) {
      toastStore.error('Failed to save player to Local Storage.');
      return false;
    }

    set(updatedPlayers);
    toastStore.success(`Player "${cleanName}" added successfully.`);
    return true;
  },

  /**
   * Update an existing player with validation.
   * @param {string} id
   * @param {Object} playerInput 
   * @returns {boolean} True if updated successfully, false otherwise
   */
  updatePlayer(id, playerInput) {
    const players = get(this);
    const playerIndex = players.findIndex(p => p.id === id);

    if (playerIndex === -1) {
      toastStore.error('Player not found.');
      return false;
    }

    // Validation
    const cleanName = (playerInput.name || '').trim();
    const cleanCountry = (playerInput.country || '').trim();
    const age = Number(playerInput.age);
    const rating = Number(playerInput.rating);

    if (!cleanName) {
      toastStore.error('Player name is required.');
      return false;
    }
    if (players.some(p => p.name.toLowerCase() === cleanName.toLowerCase() && p.id !== id)) {
      toastStore.error(`A player named "${cleanName}" already exists.`);
      return false;
    }
    if (isNaN(age) || age <= 0) {
      toastStore.error('Age must be a positive number.');
      return false;
    }
    if (isNaN(rating) || rating < 0) {
      toastStore.error('Rating must be a non-negative number.');
      return false;
    }
    if (!cleanCountry) {
      toastStore.error('Country is required.');
      return false;
    }

    const updatedPlayers = [...players];
    updatedPlayers[playerIndex] = {
      id,
      name: cleanName,
      age,
      rating,
      country: cleanCountry
    };

    const success = db.save('players', updatedPlayers);
    if (!success) {
      toastStore.error('Failed to save changes to Local Storage.');
      return false;
    }

    set(updatedPlayers);
    toastStore.success(`Player "${cleanName}" updated successfully.`);
    return true;
  },

  /**
   * Delete a player by ID.
   * @param {string} id 
   * @returns {boolean} True if deleted successfully
   */
  deletePlayer(id) {
    const players = get(this);
    const player = players.find(p => p.id === id);

    if (!player) {
      toastStore.error('Player not found.');
      return false;
    }

    const updatedPlayers = players.filter(p => p.id !== id);
    const success = db.save('players', updatedPlayers);

    if (!success) {
      toastStore.error('Failed to update Local Storage after deletion.');
      return false;
    }

    set(updatedPlayers);
    toastStore.success(`Player "${player.name}" deleted successfully.`);

    // Note: We need to trigger updates in tournaments to remove this player if they are enrolled.
    // This will be handled reactively or explicitly by our tournamentStore.
    return true;
  }
};
