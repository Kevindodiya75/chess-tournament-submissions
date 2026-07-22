const express = require("express");
const router = express.Router();
const db = require("../database");

// Get all tournaments
router.get("/", (req, res) => {
    const tournaments = db.prepare(
        "SELECT * FROM tournaments ORDER BY id DESC"
    ).all();

    res.json(tournaments);
});

// Create tournament
router.post("/", (req, res) => {

    const { name, location, date } = req.body;

    const result = db.prepare(`
        INSERT INTO tournaments(name,location,date)
        VALUES(?,?,?)
    `).run(name, location, date);

    res.json({
        success: true,
        id: result.lastInsertRowid
    });

});

// Update tournament
router.put("/:id", (req, res) => {

    const { name, location, date } = req.body;

    db.prepare(`
        UPDATE tournaments
        SET
        name=?,
        location=?,
        date=?
        WHERE id=?
    `).run(
        name,
        location,
        date,
        req.params.id
    );

    res.json({
        success: true
    });

});

// Delete tournament
router.delete("/:id", (req, res) => {

    db.prepare(`
        DELETE FROM tournaments
        WHERE id=?
    `).run(req.params.id);

    res.json({
        success: true
    });

});

module.exports = router;