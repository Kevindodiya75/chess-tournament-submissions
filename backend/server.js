const express = require("express");
const { connectDatabase } = require("./database/database");
const playerRoutes = require("./routes/playerRoutes");  //importing the playerRoutes module
const tournamentRoutes = require("./routes/tournamentRoutes");
const matchRoutes = require("./routes/matchRoutes");


const app = express();

app.use(express.json());
app.use("/players", playerRoutes); // registering the playerRoutes module with the "/players" route
app.use("/tournaments", tournamentRoutes);
app.use("/matches", matchRoutes);

async function startServer() {
  await connectDatabase();

  app.listen(3000, () => {
    console.log("Server running on http://localhost:3000");
  });
}

startServer();