import { describe, it, expect } from 'vitest';
import { generatePairings } from '../src/lib/pairing.js';

describe('Pairing Engine Unit Tests', () => {
  it('should pair an even number of players correctly without BYE', () => {
    const players = [1, 2, 3, 4];
    const matches = generatePairings(players, [], 1);

    expect(matches).toHaveLength(2);
    expect(matches.every(m => m.winnerId === null)).toBe(true);
    expect(matches.every(m => m.status === 'Pending')).toBe(true);
    expect(matches.every(m => m.roundNumber === 1)).toBe(true);
  });

  it('should handle odd number of players by assigning a BYE match with 1 point', () => {
    const players = [101, 102, 103, 104, 105];
    const matches = generatePairings(players, [], 1);

    expect(matches).toHaveLength(3); // 2 standard pairings + 1 BYE match
    
    const byeMatch = matches.find(m => m.winnerId === 'BYE');
    expect(byeMatch).toBeDefined();
    expect(byeMatch.player2Id).toBeNull();
    expect(byeMatch.status).toBe('Completed');
    expect(byeMatch.score1).toBe(1);
    expect(byeMatch.score2).toBe(0);
  });

  it('should not assign a BYE to a player who already received a BYE in previous rounds if possible', () => {
    const players = [1, 2, 3];
    const previousMatches = [
      { roundNumber: 1, player1Id: 1, player2Id: null, winnerId: 'BYE', status: 'Completed' }
    ];

    const round2Matches = generatePairings(players, previousMatches, 2);
    const byeMatch = round2Matches.find(m => m.winnerId === 'BYE');

    expect(byeMatch.player1Id).not.toBe(1); // Player 1 had BYE in round 1
  });
});
