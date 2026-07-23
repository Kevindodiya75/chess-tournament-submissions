import { writable, get } from 'svelte/store';
import { db } from '../utils/database.js';
import { toastStore } from './toastStore.js';
import { playerStore } from './playerStore.js';

// Helper to get today's date in YYYY-MM-DD local time format
export function getTodayDateString() {
  const d = new Date();
  const year = d.getFullYear();
  const month = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

/**
 * Derives the status of a tournament based on date and match completion state.
 * @param {Object} tournament 
 * @param {Array} matches 
 * @returns {'Upcoming' | 'Ongoing' | 'Completed'}
 */
export function deriveTournamentStatus(tournament, matches) {
  const today = getTodayDateString();
  const tournamentMatches = matches.filter(m => m.tournamentId === tournament.id);

  // If matches have been generated, check if they are all completed
  if (tournamentMatches.length > 0) {
    const allFinished = tournamentMatches.every(m => m.winnerId !== null);
    return allFinished ? 'Completed' : 'Ongoing';
  }

  // If no matches are generated, determine status purely by date comparison
  if (tournament.date > today) {
    return 'Upcoming';
  } else if (tournament.date === today) {
    return 'Ongoing';
  } else {
    return 'Completed'; // Date is in the past and no matches were generated
  }
}

// Load raw tournaments
const initialTournaments = db.get('tournaments') || [];
const { subscribe, set, update } = writable(initialTournaments);

// Clean up tournaments when players change (remove deleted players)
playerStore.subscribe(players => {
  update(tournaments => {
    let changed = false;
    const playerIds = new Set(players.map(p => p.id));
    
    const updated = tournaments.map(t => {
      const filteredIds = t.playerIds.filter(id => playerIds.has(id));
      if (filteredIds.length !== t.playerIds.length) {
        changed = true;
        return { ...t, playerIds: filteredIds };
      }
      return t;
    });

    if (changed) {
      db.save('tournaments', updated);
      return updated;
    }
    return tournaments;
  });
});

export const tournamentStore = {
  subscribe,

  /**
   * Helper to fetch tournaments with status derived dynamically using matches.
   * @param {Array} matches Current list of matches
   * @returns {Array} Tournaments with status attached
   */
  getTournamentsWithStatus(matches) {
    const tournaments = get(this);
    return tournaments.map(t => ({
      ...t,
      status: deriveTournamentStatus(t, matches)
    }));
  },

  /**
   * Create a new tournament.
   */
  createTournament(tournamentInput) {
    const tournaments = get(this);
    
    // Validation
    const cleanName = (tournamentInput.name || '').trim();
    const cleanLocation = (tournamentInput.location || '').trim();
    const maxPlayers = Number(tournamentInput.maxPlayers);
    const date = (tournamentInput.date || '').trim();

    if (!cleanName) {
      toastStore.error('Tournament name is required.');
      return false;
    }
    if (tournaments.some(t => t.name.toLowerCase() === cleanName.toLowerCase())) {
      toastStore.error(`A tournament named "${cleanName}" already exists.`);
      return false;
    }
    if (!cleanLocation) {
      toastStore.error('Location is required.');
      return false;
    }
    if (!date) {
      toastStore.error('Date is required.');
      return false;
    }
    // Basic date validation
    if (isNaN(Date.parse(date))) {
      toastStore.error('Invalid date format.');
      return false;
    }
    if (isNaN(maxPlayers) || maxPlayers < 2) {
      toastStore.error('Maximum players must be at least 2.');
      return false;
    }

    const newTournament = {
      id: crypto.randomUUID(),
      name: cleanName,
      location: cleanLocation,
      date,
      maxPlayers,
      playerIds: [] // Initially empty
    };

    const updatedTournaments = [...tournaments, newTournament];

    const success = db.save('tournaments', updatedTournaments);
    if (!success) {
      toastStore.error('Failed to save tournament to Local Storage.');
      return false;
    }

    set(updatedTournaments);
    toastStore.success(`Tournament "${cleanName}" created successfully.`);
    return true;
  },

  /**
   * Update an existing tournament.
   */
  updateTournament(id, tournamentInput) {
    const tournaments = get(this);
    const index = tournaments.findIndex(t => t.id === id);

    if (index === -1) {
      toastStore.error('Tournament not found.');
      return false;
    }

    // Validation
    const cleanName = (tournamentInput.name || '').trim();
    const cleanLocation = (tournamentInput.location || '').trim();
    const maxPlayers = Number(tournamentInput.maxPlayers);
    const date = (tournamentInput.date || '').trim();

    if (!cleanName) {
      toastStore.error('Tournament name is required.');
      return false;
    }
    if (tournaments.some(t => t.name.toLowerCase() === cleanName.toLowerCase() && t.id !== id)) {
      toastStore.error(`A tournament named "${cleanName}" already exists.`);
      return false;
    }
    if (!cleanLocation) {
      toastStore.error('Location is required.');
      return false;
    }
    if (!date) {
      toastStore.error('Date is required.');
      return false;
    }
    if (isNaN(Date.parse(date))) {
      toastStore.error('Invalid date format.');
      return false;
    }
    if (isNaN(maxPlayers) || maxPlayers < 2) {
      toastStore.error('Maximum players must be at least 2.');
      return false;
    }

    const tournament = tournaments[index];
    if (tournament.playerIds.length > maxPlayers) {
      toastStore.error(`Cannot reduce max players below registered player count (${tournament.playerIds.length}).`);
      return false;
    }

    const updatedTournaments = [...tournaments];
    updatedTournaments[index] = {
      ...tournament,
      name: cleanName,
      location: cleanLocation,
      date,
      maxPlayers
    };

    const success = db.save('tournaments', updatedTournaments);
    if (!success) {
      toastStore.error('Failed to save changes to Local Storage.');
      return false;
    }

    set(updatedTournaments);
    toastStore.success(`Tournament "${cleanName}" updated successfully.`);
    return true;
  },

  /**
   * Delete a tournament.
   */
  deleteTournament(id) {
    const tournaments = get(this);
    const tournament = tournaments.find(t => t.id === id);

    if (!tournament) {
      toastStore.error('Tournament not found.');
      return false;
    }

    const updatedTournaments = tournaments.filter(t => t.id !== id);
    const success = db.save('tournaments', updatedTournaments);

    if (!success) {
      toastStore.error('Failed to delete tournament from Local Storage.');
      return false;
    }

    set(updatedTournaments);
    toastStore.success(`Tournament "${tournament.name}" deleted successfully.`);
    return true;
  },

  /**
   * Add/Sync list of players to a tournament.
   */
  registerPlayers(tournamentId, selectedPlayerIds) {
    const tournaments = get(this);
    const index = tournaments.findIndex(t => t.id === tournamentId);

    if (index === -1) {
      toastStore.error('Tournament not found.');
      return false;
    }

    const tournament = tournaments[index];

    // Ensure we do not exceed capacity
    if (selectedPlayerIds.length > tournament.maxPlayers) {
      toastStore.error(`Failed to register players. Limit is ${tournament.maxPlayers}, but you selected ${selectedPlayerIds.length}.`);
      return false;
    }

    const updatedTournaments = [...tournaments];
    updatedTournaments[index] = {
      ...tournament,
      playerIds: [...selectedPlayerIds]
    };

    const success = db.save('tournaments', updatedTournaments);
    if (!success) {
      toastStore.error('Failed to save registrations to Local Storage.');
      return false;
    }

    set(updatedTournaments);
    toastStore.success('Tournament players updated successfully.');
    return true;
  }
};
