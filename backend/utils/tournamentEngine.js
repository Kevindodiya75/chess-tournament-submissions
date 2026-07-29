function buildNextRoundMatches(winners, roundNumber) {
  if (!Array.isArray(winners) || winners.length < 2) {
    return [];
  }

  const matches = [];
  const playerIds = [...winners];

  if (playerIds.length === 2) {
    return [{ playerIds: [playerIds[0], playerIds[1]], round: roundNumber }];
  }

  for (let index = 0; index < playerIds.length; index += 2) {
    const firstPlayer = playerIds[index];
    const secondPlayer = playerIds[index + 1];

    // Safely check for null instead of truthy to prevent ID 0 from failing
    if (secondPlayer != null) {
      matches.push({
        playerIds: [firstPlayer, secondPlayer],
        round: roundNumber
      });
    }
  }

  return matches;
}

function buildNextRoundEntrants(currentRoundEntrants, currentRoundMatches, currentRoundWinners) {
  if (!Array.isArray(currentRoundEntrants) || !Array.isArray(currentRoundWinners)) {
    return [];
  }

  const playersInMatches = new Set();

  for (const match of currentRoundMatches) {
    const firstPlayer = match.player1_id ?? match.player1Id;
    const secondPlayer = match.player2_id ?? match.player2Id;

    if (firstPlayer != null) playersInMatches.add(firstPlayer);
    if (secondPlayer != null) playersInMatches.add(secondPlayer);
  }

  const byePlayers = currentRoundEntrants.filter((playerId) => !playersInMatches.has(playerId));

  return [...currentRoundWinners, ...byePlayers];
}

module.exports = {
  buildNextRoundMatches,
  buildNextRoundEntrants
};