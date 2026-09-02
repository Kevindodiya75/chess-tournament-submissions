import { writable } from 'svelte/store';
import { db } from '../db/database.js';
import { generatePairings } from '../lib/pairing.js';

function createTournamentStore() {
  const { subscribe, set, update } = writable([]);

  return {
    subscribe,
    load: async () => {
      const list = await db.tournaments.toArray();
      set(list);
    },
    createTournament: async (tournament) => {
      const newTournament = {
        name: tournament.name,
        date: tournament.date || new Date().toISOString().split('T')[0],
        status: 'Draft',
        currentRound: 0,
        totalRounds: Number(tournament.totalRounds) || 3
      };
      const id = await db.tournaments.add(newTournament);
      update(list => [...list, { ...newTournament, id }]);
      return id;
    },
    updateTournament: async (id, data) => {
      await db.tournaments.update(id, data);
      update(list => list.map(t => t.id === id ? { ...t, ...data } : t));
    },
    deleteTournament: async (id) => {
      const tournament = await db.tournaments.get(id);
      if (tournament && tournament.status === 'In Progress') {
        throw new Error('Cannot delete a tournament that is currently In Progress.');
      }
      await db.transaction('rw', db.tournaments, db.tournament_players, db.matches, async () => {
        await db.tournaments.delete(id);
        await db.tournament_players.where('tournamentId').equals(id).delete();
        await db.matches.where('tournamentId').equals(id).delete();
      });
      update(list => list.filter(t => t.id !== id));
    },
    addPlayerToTournament: async (tournamentId, playerId) => {
      const existing = await db.tournament_players
        .where({ tournamentId, playerId })
        .first();
      if (!existing) {
        await db.tournament_players.add({ tournamentId, playerId });
      }
    },
    removePlayerFromTournament: async (tournamentId, playerId) => {
      const tournament = await db.tournaments.get(tournamentId);
      if (tournament && tournament.status !== 'Draft') {
        throw new Error('Cannot add/remove players once a tournament has started.');
      }
      await db.tournament_players.where({ tournamentId, playerId }).delete();
    },
    startTournament: async (tournamentId) => {
      const enrolled = await db.tournament_players.where('tournamentId').equals(tournamentId).toArray();
      if (enrolled.length < 4) {
        throw new Error('A minimum of 4 players is required to start a tournament.');
      }

      const playerIds = enrolled.map(e => e.playerId);
      const firstRoundMatches = generatePairings(playerIds, [], 1);

      await db.transaction('rw', db.tournaments, db.matches, async () => {
        await db.tournaments.update(tournamentId, {
          status: 'In Progress',
          currentRound: 1
        });
        
        for (const match of firstRoundMatches) {
          await db.matches.add({ ...match, tournamentId });
        }
      });

      update(list => list.map(t => t.id === tournamentId ? { ...t, status: 'In Progress', currentRound: 1 } : t));
    },
    nextRound: async (tournamentId) => {
      const tournament = await db.tournaments.get(tournamentId);
      const enrolled = await db.tournament_players.where('tournamentId').equals(tournamentId).toArray();
      const playerIds = enrolled.map(e => e.playerId);
      const allPreviousMatches = await db.matches.where('tournamentId').equals(tournamentId).toArray();

      // Ensure all current round matches are completed
      const pendingMatches = allPreviousMatches.filter(m => m.roundNumber === tournament.currentRound && m.status === 'Pending');
      if (pendingMatches.length > 0) {
        throw new Error('Please complete all matches in the current round before generating the next round.');
      }

      if (tournament.currentRound >= tournament.totalRounds) {
        await db.tournaments.update(tournamentId, { status: 'Completed' });
        update(list => list.map(t => t.id === tournamentId ? { ...t, status: 'Completed' } : t));
        return { completed: true };
      }

      const newRoundNumber = tournament.currentRound + 1;
      const newMatches = generatePairings(playerIds, allPreviousMatches, newRoundNumber);

      await db.transaction('rw', db.tournaments, db.matches, async () => {
        await db.tournaments.update(tournamentId, { currentRound: newRoundNumber });
        for (const match of newMatches) {
          await db.matches.add({ ...match, tournamentId });
        }
      });

      update(list => list.map(t => t.id === tournamentId ? { ...t, currentRound: newRoundNumber } : t));
      return { completed: false, round: newRoundNumber };
    },
    setMatchWinner: async (matchId, winnerId) => {
      const match = await db.matches.get(matchId);
      let score1 = 0;
      let score2 = 0;

      if (winnerId === 'DRAW') {
        score1 = 0.5;
        score2 = 0.5;
      } else if (winnerId === match.player1Id) {
        score1 = 1;
        score2 = 0;
      } else if (winnerId === match.player2Id) {
        score1 = 0;
        score2 = 1;
      }

      await db.matches.update(matchId, {
        winnerId,
        status: 'Completed',
        score1,
        score2
      });
    },
    simulateRound: async (tournamentId, roundNumber) => {
      const roundMatches = await db.matches
        .where('tournamentId').equals(tournamentId)
        .filter(m => m.roundNumber === roundNumber && m.status === 'Pending')
        .toArray();

      for (const match of roundMatches) {
        const outcomes = [match.player1Id, match.player2Id, 'DRAW'];
        const randomOutcome = outcomes[Math.floor(Math.random() * outcomes.length)];
        
        let score1 = 0;
        let score2 = 0;
        if (randomOutcome === 'DRAW') {
          score1 = 0.5;
          score2 = 0.5;
        } else if (randomOutcome === match.player1Id) {
          score1 = 1;
        } else if (randomOutcome === match.player2Id) {
          score2 = 1;
        }

        await db.matches.update(match.id, {
          winnerId: randomOutcome,
          status: 'Completed',
          score1,
          score2
        });
      }
    }
  };
}

export const tournamentStore = createTournamentStore();
