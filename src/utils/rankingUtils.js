function getPlayerName(player) {
  if (player && typeof player === 'object') {
    return player.name;
  }

  return player;
}

export function calculateRankings(matches) {
  const rankingData = {};

  function addPlayerIfNeeded(playerName) {
    if (!rankingData[playerName]) {
      rankingData[playerName] = {
        playerName,
        wins: 0,
        losses: 0,
        draws: 0,
        points: 0
      };
    }
  }

  matches.forEach(function (match) {
    if (match.status !== 'Completed') {
      return;
    }

    const player1Name = getPlayerName(match.player1);
    const player2Name = getPlayerName(match.player2);

    if (!player1Name || !player2Name) {
      return;
    }

    addPlayerIfNeeded(player1Name);
    addPlayerIfNeeded(player2Name);

    const winnerName = getPlayerName(match.winner);

    if (!winnerName || winnerName === 'Draw') {
      rankingData[player1Name].draws += 1;
      rankingData[player1Name].points += 0.5;
      rankingData[player2Name].draws += 1;
      rankingData[player2Name].points += 0.5;
    } else if (winnerName === player1Name) {
      rankingData[player1Name].wins += 1;
      rankingData[player1Name].points += 1;
      rankingData[player2Name].losses += 1;
    } else if (winnerName === player2Name) {
      rankingData[player2Name].wins += 1;
      rankingData[player2Name].points += 1;
      rankingData[player1Name].losses += 1;
    }
  });

  const rankings = Object.values(rankingData);

  rankings.sort(function (firstRanking, secondRanking) {
    if (secondRanking.points !== firstRanking.points) {
      return secondRanking.points - firstRanking.points;
    }

    return firstRanking.playerName.localeCompare(secondRanking.playerName);
  });

  return rankings;
}
