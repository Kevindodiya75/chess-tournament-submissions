-- Create Chess Tournament database schema
CREATE DATABASE IF NOT EXISTS `chess`;
USE `chess`;

-- 1. Players Table
CREATE TABLE IF NOT EXISTS `players` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL UNIQUE,
  `rating` INT DEFAULT 1200,
  `wins` INT DEFAULT 0,
  `losses` INT DEFAULT 0,
  `draws` INT DEFAULT 0,
  `createdAt` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Tournaments Table
CREATE TABLE IF NOT EXISTS `tournaments` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `date` DATE NOT NULL,
  `status` VARCHAR(50) DEFAULT 'draft',
  `currentRound` INT DEFAULT 0,
  `totalRounds` INT DEFAULT 3
) ENGINE=InnoDB;

-- 3. Tournament Players Junction Table
CREATE TABLE IF NOT EXISTS `tournament_players` (
  `tournamentId` INT NOT NULL,
  `playerId` INT NOT NULL,
  PRIMARY KEY (`tournamentId`, `playerId`),
  FOREIGN KEY (`tournamentId`) REFERENCES `tournaments`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`playerId`) REFERENCES `players`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 4. Matches Table
CREATE TABLE IF NOT EXISTS `matches` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `tournamentId` INT NOT NULL,
  `round` INT NOT NULL,
  `player1Id` INT NOT NULL,
  `player2Id` INT NULL, -- NULL indicates a bye
  `result` VARCHAR(50) NULL, -- 'player1', 'player2', 'draw', 'bye', or NULL (pending)
  FOREIGN KEY (`tournamentId`) REFERENCES `tournaments`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`player1Id`) REFERENCES `players`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`player2Id`) REFERENCES `players`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;
