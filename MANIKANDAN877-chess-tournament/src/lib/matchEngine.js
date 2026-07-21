// Core match logic for the Chess Tournament Management System.
// Implements a random-pairing single-elimination bracket:
//  - Round 1: players are shuffled and paired randomly (bye if odd count)
//  - Each match's winner is picked at random (simulating a played chess game)
//  - Winners advance; losers of the two semi-final matches play a 3rd-place match
//  - Final rankings: 1st = champion, 2nd = runner-up, 3rd = 3rd-place match winner

function shuffle(array) {
  const arr = [...array];
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
}

function uid() {
  return Date.now().toString(36) + Math.random().toString(36).slice(2, 8);
}

function makeMatch(player1Id, player2Id) {
  return {
    id: uid(),
    player1Id,
    player2Id: player2Id ?? null, // null => bye
    winnerId: player2Id == null ? player1Id : null,
    completed: player2Id == null // byes are auto-completed
  };
}

// Build round 1 from a list of player ids, randomly paired.
export function generateFirstRound(playerIds) {
  const shuffled = shuffle(playerIds);
  const matches = [];
  for (let i = 0; i < shuffled.length; i += 2) {
    if (i + 1 < shuffled.length) {
      matches.push(makeMatch(shuffled[i], shuffled[i + 1]));
    } else {
      matches.push(makeMatch(shuffled[i], null)); // bye
    }
  }
  return matches;
}

// Randomly decide a winner for every uncompleted match in a round.
export function playRound(round) {
  return round.map(match => {
    if (match.completed) return match;
    const winnerId = Math.random() < 0.5 ? match.player1Id : match.player2Id;
    return { ...match, winnerId, completed: true };
  });
}

// Given a completed round, build the next round from its winners.
export function generateNextRound(previousRound) {
  const winners = previousRound.map(m => m.winnerId);
  const matches = [];
  for (let i = 0; i < winners.length; i += 2) {
    if (i + 1 < winners.length) {
      matches.push(makeMatch(winners[i], winners[i + 1]));
    } else {
      matches.push(makeMatch(winners[i], null)); // bye through to next stage
    }
  }
  return matches;
}

// The semi-final round is the second-to-last round before the 1-match final.
// Its losers play the 3rd place match.
export function getSemiFinalLosers(rounds) {
  // Find the round that had exactly 2 matches (semi-finals feeding a 1-match final)
  const semiFinalRound = rounds.find(r => r.length === 2);
  if (!semiFinalRound) return null;
  return semiFinalRound.map(m =>
    m.winnerId === m.player1Id ? m.player2Id : m.player1Id
  ).filter(Boolean);
}

// Compute final rankings once the tournament final (and 3rd place match) are done.
export function computeRankings(rounds, thirdPlaceMatch) {
  const finalRound = rounds[rounds.length - 1];
  if (!finalRound || finalRound.length !== 1 || !finalRound[0].completed) return null;

  const final = finalRound[0];
  const champion = final.winnerId;
  const runnerUp = final.winnerId === final.player1Id ? final.player2Id : final.player1Id;

  let third = null;
  if (thirdPlaceMatch && thirdPlaceMatch.completed) {
    third = thirdPlaceMatch.winnerId;
  }

  return { first: champion, second: runnerUp, third };
}
