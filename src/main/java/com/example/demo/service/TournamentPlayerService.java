package com.example.demo.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.*;
import com.example.demo.entity.Player;
import com.example.demo.entity.Tournament;
import com.example.demo.entity.TournamentPlayer;
import com.example.demo.repository.PlayerRepository;
import com.example.demo.repository.TournamentPlayerRepository;
import com.example.demo.repository.TournamentRepository;

@Service
public class TournamentPlayerService {

    @Autowired
    private TournamentPlayerRepository tournamentPlayerRepository;

    @Autowired
    private TournamentRepository tournamentRepository;

    @Autowired
    private PlayerRepository playerRepository;
    public List<TournamentPlayer> getPlayersByTournament(Long tournamentId) {
        return tournamentPlayerRepository.findByTournament_TournamentId(tournamentId);
    }

    // Add Player to Tournament
    public TournamentPlayer addPlayerToTournament(Long tournamentId, Long playerId) {

        Tournament tournament = tournamentRepository.findById(tournamentId)
                .orElseThrow(() -> new RuntimeException("Tournament not found"));

        Player player = playerRepository.findById(playerId)
                .orElseThrow(() -> new RuntimeException("Player not found"));

        // Check duplicate entry
        if (tournamentPlayerRepository.existsByTournamentAndPlayer(tournament, player)) {
            throw new RuntimeException("Player already added to this tournament");
        }

        TournamentPlayer tournamentPlayer = new TournamentPlayer();
        tournamentPlayer.setTournament(tournament);
        tournamentPlayer.setPlayer(player);

        return tournamentPlayerRepository.save(tournamentPlayer);
    }

}