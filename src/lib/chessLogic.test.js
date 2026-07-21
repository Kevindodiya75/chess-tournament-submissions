import { describe, expect, it } from 'vitest'
import { buildMatches, computeRankings, createPlayer, createTournament } from './chessLogic'

describe('chess tournament logic', () => {
  it('creates a tournament with players', () => {
    const tournament = createTournament('t1', 'Spring Open', ['p1', 'p2'])

    expect(tournament.name).toBe('Spring Open')
    expect(tournament.players).toEqual(['p1', 'p2'])
  })

  it('builds random matches and picks a winner', () => {
    const matches = buildMatches(['p1', 'p2', 'p3', 'p4'], () => 0.2)

    expect(matches).toHaveLength(2)
    expect(matches[0].playerA).toBeDefined()
    expect(matches[0].playerB).toBeDefined()
    expect(matches[0].winner).toBeTruthy()
  })

  it('computes rankings with wins', () => {
    const players = [createPlayer('p1', 'Rahul'), createPlayer('p2', 'Arjun'), createPlayer('p3', 'Priya')]
    const matches = [
      { playerA: 'p1', playerB: 'p2', winner: 'p1' },
      { playerA: 'p1', playerB: 'p3', winner: 'p3' }
    ]

    const rankings = computeRankings(players, matches)

    expect(rankings[0].name).toBe('Priya')
    expect(rankings[0].wins).toBe(1)
    expect(rankings[1].name).toBe('Rahul')
  })
})
