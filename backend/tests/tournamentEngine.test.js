const test = require('node:test');
const assert = require('node:assert/strict');

const {
  buildNextRoundMatches,
  buildNextRoundEntrants,
  selectRoundChampion
} = require('../utils/tournamentEngine');

test('buildNextRoundMatches creates knockout matches for the next round', () => {
  const matches = buildNextRoundMatches([1, 2, 3, 4], 2);

  assert.equal(matches.length, 2);
  assert.deepEqual(
    matches.map((match) => match.playerIds),
    [[1, 2], [3, 4]]
  );
  assert.ok(matches.every((match) => match.round === 2));
});

for (const playerCount of [2, 4, 6, 8, 10, 12]) {
  test(`buildNextRoundMatches handles ${playerCount} players`, () => {
    const players = Array.from({ length: playerCount }, (_, index) => index + 1);
    const matches = buildNextRoundMatches(players, 1);

    assert.equal(matches.length, playerCount / 2);
    assert.ok(matches.every((match) => match.round === 1));
    assert.ok(matches.every((match) => match.playerIds.length === 2));
  });
}

test('buildNextRoundEntrants carries a bye player into the next round', () => {
  const entrants = [1, 2, 3, 4, 5];
  const matches = [
    { player1_id: 1, player2_id: 2 },
    { player1_id: 3, player2_id: 4 }
  ];
  const winners = [11, 12];

  const nextEntrants = buildNextRoundEntrants(entrants, matches, winners);

  assert.deepEqual(nextEntrants, [11, 12, 5]);
});

test('selectRoundChampion picks the player with the most wins', () => {
  const champion = selectRoundChampion([
    { winnerId: 1 },
    { winnerId: 2 },
    { winnerId: 2 },
    { winnerId: 3 }
  ]);

  assert.equal(champion, 2);
});

test('selectRoundChampion uses a random toss when the final round is tied', () => {
  const champion = selectRoundChampion([
    { winnerId: 1 },
    { winnerId: 2 },
    { winnerId: 3 }
  ]);

  assert.ok([1, 2, 3].includes(champion));
});
