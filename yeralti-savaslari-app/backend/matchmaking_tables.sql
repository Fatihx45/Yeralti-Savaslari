-- Yeraltı Savaşları — Küresel Hızlı Eşleşme (Global Matchmaking) Tabloları
-- phpMyAdmin -> Veritabanınızı seçin -> İçe Aktar (Import) veya SQL sekmesinde çalıştırın.

CREATE TABLE IF NOT EXISTS global_match_rooms (
  id INT AUTO_INCREMENT PRIMARY KEY,
  room_code VARCHAR(8) NOT NULL,
  grid_seed INT NOT NULL,
  max_players INT DEFAULT 4,
  status ENUM('waiting','started','closed') DEFAULT 'waiting',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS global_match_players (
  id INT AUTO_INCREMENT PRIMARY KEY,
  room_id INT NOT NULL,
  player_id INT NOT NULL,
  username VARCHAR(32) NOT NULL,
  country_code VARCHAR(8) DEFAULT 'TR',
  joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_room_player (room_id, player_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
