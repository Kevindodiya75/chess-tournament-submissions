const sqlite3 = require("sqlite3");
const { open } = require("sqlite");
const path = require("path");
const fs = require("fs");

let db;

async function connectDatabase() {
  // Use Render persistent disk if available
  const dbDirectory =
    process.env.NODE_ENV === "production"
      ? "/opt/render/project/data"
      : __dirname;

  // Create directory if it doesn't exist
  if (!fs.existsSync(dbDirectory)) {
    fs.mkdirSync(dbDirectory, { recursive: true });
  }

  db = await open({
    filename: path.join(dbDirectory, "chess.db"),
    driver: sqlite3.Database
  });

  const schema = fs.readFileSync(
    path.join(__dirname, "schema.sql"),
    "utf8"
  );
  await db.exec(schema);

  console.log("Database Connected");

  return db;
}

function getDatabase() {
  return db;
}

module.exports = {
  connectDatabase,
  getDatabase
};