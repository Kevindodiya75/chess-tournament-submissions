const express = require("express");
const router = express.Router();
const db = require("../database");


// Get players of a tournament
router.get("/:tournamentId", (req, res) => {

    const players = db.prepare(`
        SELECT players.*
        FROM tournament_players
        JOIN players
        ON players.id = tournament_players.player_id
        WHERE tournament_players.tournament_id = ?
    `).all(req.params.tournamentId);


    res.json(players);

});



// Add player to tournament
router.post("/", (req, res) => {



    if (!req.body) {
        return res.status(400).json({
            error: "Request body missing"
        });
    }


    const { tournament_id, player_id } = req.body;


    db.prepare(`
        INSERT INTO tournament_players
        (
            tournament_id,
            player_id
        )
        VALUES (?,?)
    `).run(
        tournament_id,
        player_id
    );


    res.json({
        success:true
    });

});



module.exports = router;