const express = require("express");
const cors = require("cors");
const db = require("./database");

const playerRoutes = require("./routes/playerRoutes");
const tournamentRoutes = require("./routes/tournamentRoutes");
const tournamentPlayerRoutes = require("./routes/tournamentPlayerRoutes");
const matchRoutes = require("./routes/matchRoutes");
const rankingRoutes = require("./routes/rankingRoutes");

const app = express();

app.use(cors());
app.use(express.json());

app.use("/players", playerRoutes);
app.use("/tournaments", tournamentRoutes);
app.use("/tournamentPlayers", tournamentPlayerRoutes);
app.use("/matches", matchRoutes);
app.use("/rankings", rankingRoutes);

// Test Route
app.get("/", (req, res) => {
    res.json({
        message: "Chess Tournament Backend Running 🚀"
    });
});


const PORT = 5000;

app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);
});