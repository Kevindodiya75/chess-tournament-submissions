package com.example.demo.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.example.demo.entity.Player;
import com.example.demo.repository.PlayerRepository;

@Service
public class PlayerService {

    @Autowired
    private PlayerRepository playerRepository;

    // Save Player
    public Player savePlayer(Player player) {
        return playerRepository.save(player);
    }

    // Get All Players
    public List<Player> getAllPlayers() {
        return playerRepository.findAll();
    }

    // Get Player By ID
    public Player getPlayerById(Long id) {
        return playerRepository.findById(id).orElse(null);
    }

    // Update Player
    public Player updatePlayer(Long id, Player player) {

        Player existingPlayer = playerRepository.findById(id).orElse(null);

        if (existingPlayer != null) {

            existingPlayer.setPlayerName(player.getPlayerName());
            existingPlayer.setAge(player.getAge());
            existingPlayer.setGender(player.getGender());
            existingPlayer.setEmail(player.getEmail());
            existingPlayer.setCountry(player.getCountry());
            existingPlayer.setRating(player.getRating());

            return playerRepository.save(existingPlayer);
        }

        return null;
    }

    // Delete Player
    public String deletePlayer(Long id) {
        playerRepository.deleteById(id);
        return "Player Deleted Successfully";
    }

}