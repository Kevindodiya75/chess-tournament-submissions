package com.example.demo.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import com.example.demo.entity.Player;
import com.example.demo.service.PlayerService;

@RestController
@RequestMapping("/players")
public class PlayerController {

    @Autowired
    private PlayerService playerService;

    // Create Player
    @PostMapping
    public Player savePlayer(@RequestBody Player player) {
        return playerService.savePlayer(player);
    }

    // Get All Players
    @GetMapping
    public List<Player> getAllPlayers() {
        return playerService.getAllPlayers();
    }

    // Get Player By ID
    @GetMapping("/{id}")
    public Player getPlayerById(@PathVariable Long id) {
        return playerService.getPlayerById(id);
    }

    // Update Player
    @PutMapping("/{id}")
    public Player updatePlayer(@PathVariable Long id,
                               @RequestBody Player player) {
        return playerService.updatePlayer(id, player);
    }

    // Delete Player
    @DeleteMapping("/{id}")
    public String deletePlayer(@PathVariable Long id) {
        return playerService.deletePlayer(id);
    }
}