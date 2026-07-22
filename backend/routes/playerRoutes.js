const express = require("express");
const router = express.Router();
const db = require("../database");

// GET all players
router.get("/", (req, res) => {
    const players = db.prepare("SELECT * FROM players").all();
    res.json(players);
});

// ADD player
router.post("/", (req, res) => {
    const { name, email, rating } = req.body;

    const stmt = db.prepare(`
        INSERT INTO players (name, email, rating)
        VALUES (?, ?, ?)
    `);

    const result = stmt.run(
        name,
        email || "",
        rating || 1000
    );

    res.json({
        success: true,
        id: result.lastInsertRowid
    });
});

// UPDATE player
router.put("/:id", (req, res) => {
    const { name, email, rating } = req.body;

    db.prepare(`
        UPDATE players
        SET name=?, email=?, rating=?
        WHERE id=?
    `).run(name, email, rating, req.params.id);

    res.json({
        success: true
    });
});

// DELETE player
router.delete("/:id", (req, res) => {

    db.prepare(`
        DELETE FROM players
        WHERE id=?
    `).run(req.params.id);

    res.json({
        success: true
    });
});

module.exports = router;