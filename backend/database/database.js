const sqlite3 = require("sqlite3");
const { open } = require("sqlite");
const path = require("path");
const fs = require("fs");

let db;

async function connectDatabase() {
  db = await open({
    filename: path.join(__dirname, "chess.db"),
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