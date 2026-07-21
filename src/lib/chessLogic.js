export function shuffleItems(items, random = Math.random) {
  const copy = [...items]
  for (let index = copy.length - 1; index > 0; index -= 1) {
    const swapIndex = Math.floor(random() * (index + 1))
    ;[copy[index], copy[swapIndex]] = [copy[swapIndex], copy[index]]
  }
  return copy
}

export function createPlayer(id, name, rating = 0, country = 'Unknown') {
  return {
    id,
    name: name.trim(),
    rating: Number(rating) || 0,
    country: country.trim() || 'Unknown'
  }
}

export function createTournament(id, name, formatOrPlayers = 'Swiss', players = []) {
  const isPlayersArray = Array.isArray(formatOrPlayers)
  const resolvedFormat = isPlayersArray ? 'Swiss' : formatOrPlayers
  const resolvedPlayers = isPlayersArray ? formatOrPlayers : players

  return {
    id,
    name: name.trim(),
    format: resolvedFormat,
    players: Array.isArray(resolvedPlayers) ? [...resolvedPlayers] : []
  }
}

export function buildMatches(playerIds, random = Math.random) {
  const shuffled = shuffleItems(playerIds, random)
  const matches = []

  for (let index = 0; index < shuffled.length; index += 2) {
    const playerA = shuffled[index]
    const playerB = shuffled[index + 1]

    if (!playerB) {
      continue
    }

    const winner = random() < 0.5 ? playerA : playerB

    matches.push({
      playerA,
      playerB,
      winner
    })
  }

  return matches
}

export function computeRankings(players, matches) {
  const wins = players.reduce((stats, player) => {
    stats[player.id] = 0
    return stats
  }, {})

  matches.forEach((match) => {
    if (match.winner) {
      wins[match.winner] = (wins[match.winner] || 0) + 1
    }
  })

  return players
    .map((player) => ({
      ...player,
      wins: wins[player.id] || 0
    }))
    .sort((left, right) => right.wins - left.wins || left.name.localeCompare(right.name))
}
