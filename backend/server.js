require("dotenv").config();
const express = require("express");
const cors = require("cors");

const { connectDatabase } = require("./database/database");

const playerRoutes = require("./routes/playerRoutes");
const tournamentRoutes = require("./routes/tournamentRoutes");
const matchRoutes = require("./routes/matchRoutes");
const rankingRoutes = require("./routes/rankingRoutes");

const app = express();

// Enable CORS
app.use(cors());

// Parse JSON
app.use(express.json());

// Routes
app.use("/players", playerRoutes);
app.use("/tournaments", tournamentRoutes);
app.use("/matches", matchRoutes);
app.use(rankingRoutes);

async function startServer() {
  await connectDatabase();

  const PORT = process.env.PORT || 3000;

  app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
  });
}

startServer();