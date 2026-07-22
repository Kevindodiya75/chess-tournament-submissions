// const player = require("./players");

// // Add Players
// player.addPlayer("Virat", 28, 1800);
// player.addPlayer("Rohit", 30, 1700);
// player.addPlayer("Sachin", 35, 2000);

// // View Players
// setTimeout(() => {
//     player.viewPlayers();
// }, 500);

// const tournament = require("./tournaments");

// Add Tournament
// tournament.addTournament("Nagpur Chess Championship", "Nagpur");
// tournament.addTournament("Mumbai Open", "Mumbai");

// // Wait then View
// setTimeout(() => {
//     tournament.viewTournament();
// }, 500);
// const tournament = require("./tournaments");

// tournament.updateTournament(
//     2,
//     "Mumbai District Championship",
//     "Mumbai"
// );

// setTimeout(() => {
//     tournament.viewTournament();
// }, 500);

// const tournament = require("./tournaments");

// // Tournament ID = 1
// // Player IDs = 1,2,3

// tournament.addPlayerToTournament(1,1);
// tournament.addPlayerToTournament(1,2);
// tournament.addPlayerToTournament(1,3);

// setTimeout(() => {
//     tournament.viewTournamentPlayers(1);
// }, 500);
// const tournament = require("./tournaments");

// // Tournament ID = 1
// // Player IDs = 1,2,3

// tournament.addPlayerToTournament(1,1);
// tournament.addPlayerToTournament(1,2);
// tournament.addPlayerToTournament(1,3);

// setTimeout(() => {
//     tournament.viewTournamentPlayers(1);
// }, 500);

// const match = require("./matches");

// match.generateMatches(1);

// const match = require("./matches");

// match.generateMatches(1);

// setTimeout(() => {
//     match.viewMatches();
// }, 1000);
const ranking = require("./ranking");

ranking.showRanking();