/**
 * Computes standings and leaderboard statistics for a tournament.
 * 
 * Rules:
 * Win = 1.0 point
 * Draw = 0.5 points
 * Loss = 0.0 points
 * Bye = 1.0 point (automatic win)
 * 
 * @param {Array<Object>} players - Array of registered player objects ({id, name, fideRating})
 * @param {Array<Object>} matches - Array of match objects ({player1Id, player2Id, winnerId, status})
 * @returns {Array<Object>} Sorted leaderboard array with rank, stats, and tiebreakers
 */
export function calculateLeaderboard(players, matches) {
  const statsMap = {};

  players.forEach(p => {
    statsMap[p.id] = {
      id: p.id,
      name: p.name,
      fideRating: p.fideRating || 0,
      points: 0,
      played: 0,
      wins: 0,
      draws: 0,
      losses: 0,
      byes: 0
    };
  });

  matches.forEach(m => {
    if (m.status !== 'Completed') return;

    const p1 = statsMap[m.player1Id];
    const p2 = statsMap[m.player2Id];

    if (m.winnerId === 'BYE') {
      if (p1) {
        p1.points += 1;
        p1.byes += 1;
        p1.wins += 1;
      }
    } else if (m.winnerId === 'DRAW') {
      if (p1) {
        p1.points += 0.5;
        p1.draws += 1;
        p1.played += 1;
      }
      if (p2) {
        p2.points += 0.5;
        p2.draws += 1;
        p2.played += 1;
      }
    } else if (m.winnerId) {
      if (p1 && m.winnerId === p1.id) {
        p1.points += 1;
        p1.wins += 1;
        p1.played += 1;
        if (p2) {
          p2.losses += 1;
          p2.played += 1;
        }
      } else if (p2 && m.winnerId === p2.id) {
        p2.points += 1;
        p2.wins += 1;
        p2.played += 1;
        if (p1) {
          p1.losses += 1;
          p1.played += 1;
        }
      }
    }
  });

  // Convert to array and sort by points descending, wins descending, then FIDE rating descending
  const standings = Object.values(statsMap).sort((a, b) => {
    if (b.points !== a.points) return b.points - a.points;
    if (b.wins !== a.wins) return b.wins - a.wins;
    return b.fideRating - a.fideRating;
  });

  // Assign ranks
  standings.forEach((player, index) => {
    player.rank = index + 1;
  });

  return standings;
}
