package com.example.demo.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.example.demo.entity.TournamentPlayer;
import com.example.demo.service.TournamentPlayerService;
import com.example.demo.repository.TournamentPlayerRepository;
import java.util.List;

@RestController
@RequestMapping("/tournament-player")
public class TournamentPlayerController {

    @Autowired
    private TournamentPlayerService tournamentPlayerService;
    @Autowired
    private TournamentPlayerRepository tournamentPlayerRepository;
    
    @GetMapping("/tournament/{id}")
    public List<TournamentPlayer> getPlayers(@PathVariable Long id) {

        return tournamentPlayerRepository.findByTournament_TournamentId(id);

    }
    @PostMapping("/{tournamentId}/{playerId}")
    public ResponseEntity<?> addPlayer(@PathVariable Long tournamentId,
                                       @PathVariable Long playerId) {

        try {
            TournamentPlayer result =
                    tournamentPlayerService.addPlayerToTournament(tournamentId, playerId);

            return ResponseEntity.ok(result);

        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}	