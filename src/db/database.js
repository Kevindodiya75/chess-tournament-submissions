import Dexie from 'dexie';

export const db = new Dexie('ChessTournamentDB');

// Database Schema & Indices
db.version(1).stores({
  players: '++id, name, fideRating, createdAt',
  tournaments: '++id, name, date, status, currentRound, totalRounds',
  tournament_players: '++id, tournamentId, playerId',
  matches: '++id, tournamentId, roundNumber, player1Id, player2Id, winnerId, status'
});

// Helper for initial seed data
export async function seedInitialData() {
  const count = await db.players.count();
  if (count === 0) {
    const defaultPlayers = [
      { name: 'Magnus Carlsen', fideRating: 2832, createdAt: new Date().toISOString() },
      { name: 'Hikaru Nakamura', fideRating: 2802, createdAt: new Date().toISOString() },
      { name: 'Fabiano Caruana', fideRating: 2795, createdAt: new Date().toISOString() },
      { name: 'Alireza Firouzja', fideRating: 2759, createdAt: new Date().toISOString() },
      { name: 'Gukesh D', fideRating: 2794, createdAt: new Date().toISOString() },
      { name: 'Praggnanandhaa R', fideRating: 2755, createdAt: new Date().toISOString() }
    ];
    await db.players.bulkAdd(defaultPlayers);
  }
}
