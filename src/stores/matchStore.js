import { writable, get, derived } from 'svelte/store';
import { db } from '../utils/database.js';
import { toastStore } from './toastStore.js';
import { playerStore } from './playerStore.js';
import { tournamentStore } from './tournamentStore.js';
import { shuffle } from '../utils/shuffle.js';
import { calculateRankings } from '../utils/ranking.js';

// Retrieve initial matches from DB
const initialMatches = db.get('matches') || [];
const { subscribe, set, update } = writable(initialMatches);

export const matchStore = {
  subscribe,

  /**
   * Step 1: Generate pairings for the next round of a tournament.
   * Shuffles registered players, pairs them, handles odd counts with byes,
   * and saves matches with pending winner status (null).
   * 
   * @param {string} tournamentId 
   * @returns {boolean} True if pairings generated successfully
   */
  generatePairings(tournamentId) {
    const tournaments = db.get('tournaments') || [];
    const tournament = tournaments.find(t => t.id === tournamentId);

    if (!tournament) {
      toastStore.error('Tournament not found.');
      return false;
    }

    const registeredPlayerIds = tournament.playerIds || [];
    if (registeredPlayerIds.length < 2) {
      toastStore.error('Tournament must have at least 2 registered players to generate pairings.');
      return false;
    }

    const matches = get(this);
    const tournamentMatches = matches.filter(m => m.tournamentId === tournamentId);
    
    // Determine the next round number
    const currentRound = tournamentMatches.reduce((max, m) => Math.max(max, m.round), 0);
    const nextRound = currentRound + 1;

    // Shuffle players for pairing
    const shuffledPlayerIds = shuffle([...registeredPlayerIds]);
    const generatedMatches = [];
    const now = new Date();
    const dateStr = now.toISOString().split('T')[0];
    const timeStr = `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`;

    let matchNumber = 1;
    for (let i = 0; i < shuffledPlayerIds.length; i += 2) {
      const p1 = shuffledPlayerIds[i];
      const p2 = i + 1 < shuffledPlayerIds.length ? shuffledPlayerIds[i + 1] : null;

      generatedMatches.push({
        id: crypto.randomUUID(),
        tournamentId,
        round: nextRound,
        matchNumber: matchNumber++,
        player1Id: p1,
        player2Id: p2,
        winnerId: p2 === null ? 'bye' : null, // If bye, winner is auto-set to 'bye'
        date: dateStr,
        time: timeStr
      });
    }

    const updatedMatches = [...matches, ...generatedMatches];
    const success = db.save('matches', updatedMatches);

    if (!success) {
      toastStore.error('Failed to save generated pairings to Local Storage.');
      return false;
    }

    set(updatedMatches);
    toastStore.success(`Round ${nextRound} pairings generated successfully.`);
    return true;
  },

  /**
   * Step 2a: Set the winner of a single match.
   * 
   * @param {string} matchId 
   * @param {string|'draw'|'bye'|null} winnerId 
   * @returns {boolean} True if successful
   */
  setWinner(matchId, winnerId) {
    const matches = get(this);
    const index = matches.findIndex(m => m.id === matchId);

    if (index === -1) {
      toastStore.error('Match not found.');
      return false;
    }

    const updatedMatches = [...matches];
    updatedMatches[index] = {
      ...updatedMatches[index],
      winnerId
    };

    const success = db.save('matches', updatedMatches);
    if (!success) {
      toastStore.error('Failed to save match result to Local Storage.');
      return false;
    }

    set(updatedMatches);
    toastStore.success('Match result updated successfully.');
    return true;
  },

  /**
   * Step 2b: Randomly select winners for all pending matches of a tournament round.
   * 
   * @param {string} tournamentId 
   * @param {number} round 
   * @returns {boolean} True if successful
   */
  randomizeWinners(tournamentId, round) {
    const matches = get(this);
    let updatedCount = 0;

    const updatedMatches = matches.map(m => {
      if (m.tournamentId === tournamentId && m.round === round && m.winnerId === null) {
        updatedCount++;
        // Randomly select player 1, player 2, or draw
        const rand = Math.random();
        let winnerId;
        if (rand < 0.45) {
          winnerId = m.player1Id;
        } else if (rand < 0.90) {
          winnerId = m.player2Id;
        } else {
          winnerId = 'draw';
        }
        return { ...m, winnerId };
      }
      return m;
    });

    if (updatedCount === 0) {
      toastStore.info('No pending matches found for this round.');
      return false;
    }

    const success = db.save('matches', updatedMatches);
    if (!success) {
      toastStore.error('Failed to save randomized results to Local Storage.');
      return false;
    }

    set(updatedMatches);
    toastStore.success(`Randomized winners for ${updatedCount} matches.`);
    return true;
  },

  /**
   * Delete matches associated with a tournament (used when a tournament is deleted).
   * 
   * @param {string} tournamentId 
   */
  deleteTournamentMatches(tournamentId) {
    const matches = get(this);
    const updatedMatches = matches.filter(m => m.tournamentId !== tournamentId);
    db.save('matches', updatedMatches);
    set(updatedMatches);
  }
};

/**
 * Step 3: Automatically recalculate rankings whenever a match result or player is updated.
 * A Svelte derived store that aggregates match metrics and saves results in local storage.
 */
export const rankingsStore = derived(
  [playerStore, matchStore],
  ([$players, $matches]) => {
    const standings = calculateRankings($players, $matches);
    db.save('rankings', standings);
    return standings;
  }
);
