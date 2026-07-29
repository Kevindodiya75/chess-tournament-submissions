CREATE TABLE IF NOT EXISTS Players (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    rating INTEGER NOT NULL,
    age INTEGER,
    country TEXT
);

CREATE TABLE IF NOT EXISTS Tournaments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    location TEXT NOT NULL,
    date TEXT NOT NULL,
    winner_id INTEGER,
    FOREIGN KEY(winner_id) REFERENCES Players(id)
);

CREATE TABLE IF NOT EXISTS TournamentPlayers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    player_id INTEGER NOT NULL,
    tournament_id INTEGER NOT NULL,

    FOREIGN KEY(player_id)
        REFERENCES Players(id)
        ON DELETE CASCADE,

    FOREIGN KEY(tournament_id)
        REFERENCES Tournaments(id)
        ON DELETE CASCADE,

    UNIQUE(player_id, tournament_id)
);

CREATE TABLE IF NOT EXISTS Matches (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tournament_id INTEGER NOT NULL,
    player1_id INTEGER NOT NULL,
    player2_id INTEGER NOT NULL,
    winner_id INTEGER,
    round INTEGER NOT NULL,
    FOREIGN KEY(tournament_id) REFERENCES Tournaments(id),
    FOREIGN KEY(player1_id) REFERENCES Players(id),
    FOREIGN KEY(player2_id) REFERENCES Players(id),
    FOREIGN KEY(winner_id) REFERENCES Players(id)
);