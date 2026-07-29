const express = require("express");

const router = express.Router();

const rankingController = require("../controllers/rankingController");

router.get(
  "/tournaments/:id/rankings",
  rankingController.getRankings
);

module.exports = router;