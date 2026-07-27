const express = require("express");
const { connectDatabase } = require("./database/database");

const app = express();

app.use(express.json());

const PORT = 3000;

async function startServer() {
  try {
    await connectDatabase();

    app.listen(PORT, () => {
      console.log(`Server running on http://localhost:${PORT}`);
    });
  } catch (error) {
    console.error("Failed to start server:", error);
  }
}

startServer();