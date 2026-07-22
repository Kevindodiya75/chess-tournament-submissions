const express = require("express");
const router = express.Router();
const db = require("../database");


// Generate random matches
router.post("/generate/:tournamentId", (req, res) => {

    const tournamentId = req.params.tournamentId;


    // Get players registered in tournament
    const players = db.prepare(`
        SELECT players.id, players.name
        FROM tournament_players
        JOIN players
        ON players.id = tournament_players.player_id
        WHERE tournament_players.tournament_id = ?
    `).all(tournamentId);



    if (players.length < 2) {

        return res.status(400).json({
            error: "Need at least 2 players"
        });

    }



    // Remove old matches for this tournament
    db.prepare(`
        DELETE FROM matches
        WHERE tournament_id = ?
    `).run(tournamentId);



    // Shuffle players randomly
    players.sort(() => Math.random() - 0.5);



    let matches = [];


    for (let i = 0; i < players.length - 1; i += 2) {


        const player1 = players[i];
        const player2 = players[i + 1];


        // Random winner
        const winner =
            Math.random() < 0.5
            ? player1
            : player2;



        db.prepare(`
            INSERT INTO matches
            (
                tournament_id,
                player1_id,
                player2_id,
                winner_id
            )
            VALUES (?,?,?,?)
        `).run(
            tournamentId,
            player1.id,
            player2.id,
            winner.id
        );


        matches.push({

            player1: player1.name,

            player2: player2.name,

            winner: winner.name

        });

    }


    res.json({
        success:true,
        matches
    });


});




// Get matches of tournament
router.get("/:tournamentId", (req,res)=>{


    const matches = db.prepare(`

        SELECT

        m.id,

        p1.name AS player1,

        p2.name AS player2,

        w.name AS winner


        FROM matches m


        JOIN players p1
        ON p1.id = m.player1_id


        JOIN players p2
        ON p2.id = m.player2_id


        JOIN players w
        ON w.id = m.winner_id


        WHERE m.tournament_id = ?

    `).all(req.params.tournamentId);



    res.json(matches);


});


module.exports = router;