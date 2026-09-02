/**
 * Shuffles an array in-place using Fisher-Yates algorithm
 */
export function shuffleArray(array) {
  const arr = [...array];
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
}

/**
 * Generates match pairings for a given round.
 * Handles odd player count by assigning a "BYE" to a player who hasn't had a BYE yet.
 * 
 * @param {Array<number>} playerIds - Array of participating player IDs
 * @param {Array<Object>} previousMatches - List of all previous matches in this tournament
 * @param {number} roundNumber - Current round number
 * @returns {Array<Object>} List of new match objects to create
 */
export function generatePairings(playerIds, previousMatches = [], roundNumber = 1) {
  if (!playerIds || playerIds.length < 2) {
    throw new Error('Minimum 2 players required to pair matches');
  }

  let pool = shuffleArray(playerIds);
  const matches = [];

  // Check if player count is odd
  if (pool.length % 2 !== 0) {
    // Find players who already had a BYE in previous matches
    const previousByePlayers = new Set(
      previousMatches
        .filter(m => m.winnerId === 'BYE')
        .map(m => m.player1Id)
    );

    // Pick a player who hasn't had a BYE yet, or fallback to any player
    let byePlayerIndex = pool.findIndex(id => !previousByePlayers.has(id));
    if (byePlayerIndex === -1) {
      byePlayerIndex = pool.length - 1;
    }

    const byePlayerId = pool.splice(byePlayerIndex, 1)[0];

    // Assign BYE match (automatic win, score 1 - 0)
    matches.push({
      roundNumber,
      player1Id: byePlayerId,
      player2Id: null, // BYE
      winnerId: 'BYE',
      status: 'Completed',
      score1: 1,
      score2: 0
    });
  }

  // Pair remaining players in couples
  for (let i = 0; i < pool.length; i += 2) {
    matches.push({
      roundNumber,
      player1Id: pool[i],
      player2Id: pool[i + 1],
      winnerId: null, // Pending
      status: 'Pending',
      score1: 0,
      score2: 0
    });
  }

  return matches;
}
