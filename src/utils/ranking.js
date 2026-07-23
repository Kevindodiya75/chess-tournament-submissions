/**
 * Utility for calculating player rankings and standings.
 * Computes Games Played, Wins, Losses, Draws, Points, and Win Percentage.
 * Automatically sorts by: Points (desc), Win Percentage (desc), ELO Rating (desc).
 */

/**
 * Calculates rankings based on a list of players and matches.
 * Can be filtered by a specific tournament.
 * 
 * @param {Array} players List of all players
 * @param {Array} matches List of all matches
 * @param {string|null} tournamentId Optional tournament ID to filter rankings
 * @param {Array|null} tournamentPlayerIds Optional list of player IDs registered in the tournament
 * @returns {Array} Sorted standings
 */
export function calculateRankings(players, matches, tournamentId = null, tournamentPlayerIds = null) {
  // Filter matches if tournamentId is specified
  const targetMatches = tournamentId 
    ? matches.filter(m => m.tournamentId === tournamentId)
    : matches;

  // Determine which players to include
  let targetPlayers = players;
  if (tournamentId && tournamentPlayerIds) {
    targetPlayers = players.filter(p => tournamentPlayerIds.includes(p.id));
  }

  // Initialize stats map for target players
  const stats = {};
  targetPlayers.forEach(player => {
    stats[player.id] = {
      id: player.id,
      name: player.name,
      rating: player.rating || 0,
      country: player.country || 'Unknown',
      gamesPlayed: 0,
      wins: 0,
      losses: 0,
      draws: 0,
      points: 0,
      winPercentage: 0
    };
  });

  // Aggregate match results
  targetMatches.forEach(match => {
    // Skip matches where the winner is not yet decided (winnerId is null)
    if (match.winnerId === null) return;

    const p1Id = match.player1Id;
    const p2Id = match.player2Id;

    // Handle Player 1
    if (stats[p1Id]) {
      const p1 = stats[p1Id];
      if (p2Id === null) {
        // Bye match
        p1.gamesPlayed += 1;
        p1.wins += 1;
        p1.points += 1; // 1 point for a bye
      } else if (match.winnerId === 'draw') {
        p1.gamesPlayed += 1;
        p1.draws += 1;
        p1.points += 0.5; // 0.5 points for a draw
      } else if (match.winnerId === p1Id) {
        p1.gamesPlayed += 1;
        p1.wins += 1;
        p1.points += 1; // 1 point for a win
      } else if (match.winnerId === p2Id) {
        p1.gamesPlayed += 1;
        p1.losses += 1;
        // 0 points for a loss
      }
    }

    // Handle Player 2 (if exists)
    if (p2Id && stats[p2Id]) {
      const p2 = stats[p2Id];
      if (match.winnerId === 'draw') {
        p2.gamesPlayed += 1;
        p2.draws += 1;
        p2.points += 0.5;
      } else if (match.winnerId === p2Id) {
        p2.gamesPlayed += 1;
        p2.wins += 1;
        p2.points += 1;
      } else if (match.winnerId === p1Id) {
        p2.gamesPlayed += 1;
        p2.losses += 1;
      }
    }
  });

  // Calculate Win Percentage and format list
  const standings = Object.values(stats).map(player => {
    if (player.gamesPlayed > 0) {
      player.winPercentage = Math.round((player.wins / player.gamesPlayed) * 100);
    } else {
      player.winPercentage = 0;
    }
    return player;
  });

  // Sort standings: Points (desc), Win Percentage (desc), ELO Rating (desc)
  standings.sort((a, b) => {
    if (b.points !== a.points) {
      return b.points - a.points;
    }
    if (b.winPercentage !== a.winPercentage) {
      return b.winPercentage - a.winPercentage;
    }
    return b.rating - a.rating;
  });

  return standings;
}
