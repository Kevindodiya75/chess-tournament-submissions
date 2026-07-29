const rankingModel = require("../models/rankingModel");

async function getRankings(req, res) {
  try {
    const { id } = req.params;

    const rankings = await rankingModel.getRankings(id);

    if (!rankings) {
      return res.status(404).json({
        message: "Tournament not found"
      });
    }

    res.json(rankings);
  } catch (error) {
    console.error(error);

    res.status(500).json({
      message: "Error fetching rankings"
    });
  }
}

module.exports = {
  getRankings
};