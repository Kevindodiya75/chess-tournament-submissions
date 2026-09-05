export const uid = (prefix) => `${prefix}-${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`
export const shuffle = (items) => {
  const result = [...items]
  for (let i = result.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [result[i], result[j]] = [result[j], result[i]] }
  return result
}
export const formatDate = (value) => value ? new Intl.DateTimeFormat('en', { day: 'numeric', month: 'short', year: 'numeric' }).format(new Date(`${value}T00:00:00`)) : '—'
export const rankingsFor = (tournament, players, matches) => {
  const rows = (tournament.playerIds || []).map(id => ({ ...players.find(p => p.id === id), points: 0, wins: 0, losses: 0, played: 0 }))
  const byId = Object.fromEntries(rows.map(p => [p.id, p]))
  matches.filter(m => m.tournamentId === tournament.id).forEach(m => {
    if (m.byePlayerId && byId[m.byePlayerId]) { byId[m.byePlayerId].points += 3; byId[m.byePlayerId].wins++ }
    if (m.status === 'Completed' && m.winnerId && !m.byePlayerId) { const winner = byId[m.winnerId], loser = byId[m.winnerId === m.player1Id ? m.player2Id : m.player1Id]; if (winner) { winner.points += 3; winner.wins++; winner.played++ } if (loser) { loser.losses++; loser.played++ } }
  })
  return rows.sort((a,b) => b.points-a.points || b.wins-a.wins || (b.wins/Math.max(1,b.played))-(a.wins/Math.max(1,a.played)) || b.rating-a.rating)
}
