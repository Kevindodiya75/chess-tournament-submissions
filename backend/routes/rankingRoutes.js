const express = require("express");
const router = express.Router();
const db = require("../database");


// Get tournament rankings
router.get("/:tournamentId", (req, res) => {

    const tournamentId = req.params.tournamentId;


    const rankings = db.prepare(`

        SELECT

        players.id,

        players.name,

        COUNT(matches.id) AS wins


        FROM players


        JOIN tournament_players

        ON players.id = tournament_players.player_id


        LEFT JOIN matches

        ON players.id = matches.winner_id

        AND matches.tournament_id = ?


        WHERE tournament_players.tournament_id = ?


        GROUP BY players.id


        ORDER BY wins DESC


        LIMIT 3


    `).all(
        tournamentId,
        tournamentId
    );


    res.json(rankings);

});


module.exports = router;