import { writable } from 'svelte/store';
import { db } from '../db/database.js';

function createPlayerStore() {
  const { subscribe, set, update } = writable([]);

  return {
    subscribe,
    load: async () => {
      const players = await db.players.toArray();
      set(players);
    },
    addPlayer: async (player) => {
      const newPlayer = {
        name: player.name,
        fideRating: player.fideRating ? Number(player.fideRating) : null,
        createdAt: new Date().toISOString()
      };
      const id = await db.players.add(newPlayer);
      update(list => [...list, { ...newPlayer, id }]);
      return id;
    },
    updatePlayer: async (id, updatedData) => {
      const updatePayload = {
        name: updatedData.name,
        fideRating: updatedData.fideRating ? Number(updatedData.fideRating) : null
      };
      await db.players.update(id, updatePayload);
      update(list => list.map(p => p.id === id ? { ...p, ...updatePayload } : p));
    },
    deletePlayer: async (id) => {
      // Check if player is enrolled in any active tournament
      const activeAssignments = await db.tournament_players.where('playerId').equals(id).toArray();
      if (activeAssignments.length > 0) {
        const tournamentIds = activeAssignments.map(a => a.tournamentId);
        const activeTournaments = await db.tournaments
          .where('id').anyOf(tournamentIds)
          .filter(t => t.status !== 'Completed')
          .toArray();

        if (activeTournaments.length > 0) {
          const names = activeTournaments.map(t => t.name).join(', ');
          throw new Error(`Cannot delete player. Registered in active tournament(s): ${names}`);
        }
      }

      await db.players.delete(id);
      update(list => list.filter(p => p.id !== id));
    }
  };
}

export const playerStore = createPlayerStore();
