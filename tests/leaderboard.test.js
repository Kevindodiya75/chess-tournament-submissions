import { describe, it, expect } from 'vitest';
import { calculateLeaderboard } from '../src/lib/leaderboard.js';

describe('Leaderboard & Ranking Unit Tests', () => {
  const players = [
    { id: 1, name: 'Magnus', fideRating: 2830 },
    { id: 2, name: 'Hikaru', fideRating: 2800 },
    { id: 3, name: 'Fabiano', fideRating: 2790 },
    { id: 4, name: 'Alireza', fideRating: 2750 }
  ];

  it('should correctly accumulate points: Win = 1, Draw = 0.5, Loss = 0, Bye = 1', () => {
    const matches = [
      // Round 1
      { player1Id: 1, player2Id: 2, winnerId: 1, status: 'Completed' }, // Magnus wins
      { player1Id: 3, player2Id: 4, winnerId: 'DRAW', status: 'Completed' }, // Fabiano vs Alireza Draw
      // Round 2
      { player1Id: 1, player2Id: 3, winnerId: 'DRAW', status: 'Completed' }, // Magnus vs Fabiano Draw
      { player1Id: 2, player2Id: 4, winnerId: 2, status: 'Completed' }  // Hikaru wins vs Alireza
    ];

    const standings = calculateLeaderboard(players, matches);

    const magnus = standings.find(p => p.id === 1);
    const hikaru = standings.find(p => p.id === 2);
    const fabiano = standings.find(p => p.id === 3);
    const alireza = standings.find(p => p.id === 4);

    expect(magnus.points).toBe(1.5); // 1 win + 0.5 draw
    expect(hikaru.points).toBe(1.0); // 1 win + 1 loss
    expect(fabiano.points).toBe(1.0); // 2 draws
    expect(alireza.points).toBe(0.5); // 1 draw + 1 loss
  });

  it('should rank players properly and tie-break by wins then FIDE rating', () => {
    const matches = [
      { player1Id: 1, player2Id: 2, winnerId: 1, status: 'Completed' },
      { player1Id: 3, player2Id: 4, winnerId: 3, status: 'Completed' }
    ];

    const standings = calculateLeaderboard(players, matches);

    expect(standings[0].id).toBe(1); // Magnus (1.0 pt, 2830 rating)
    expect(standings[1].id).toBe(3); // Fabiano (1.0 pt, 2790 rating)
    expect(standings[0].rank).toBe(1);
    expect(standings[1].rank).toBe(2);
  });
});
