package com.example.demo.service;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Random;

import com.example.demo.entity.TournamentPlayer;
import com.example.demo.repository.TournamentPlayerRepository;
//import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.example.demo.entity.MatchResult;
import com.example.demo.entity.Player;
import com.example.demo.entity.Tournament;
import com.example.demo.repository.MatchResultRepository;
import com.example.demo.repository.PlayerRepository;
import com.example.demo.repository.TournamentRepository;

@Service
public class MatchResultService {

    @Autowired
    private MatchResultRepository matchResultRepository;
    
    @Autowired
    private TournamentRepository tournamentRepository;

    @Autowired
    private PlayerRepository playerRepository;
    
    @Autowired
    private TournamentPlayerRepository tournamentPlayerRepository;
 
    // Save Match Result
    public MatchResult saveMatchResult(MatchResult matchResult) {

        Long tournamentId = matchResult.getTournament().getTournamentId();
        Long player1Id = matchResult.getPlayer1().getPlayerId();
        Long player2Id = matchResult.getPlayer2().getPlayerId();
        Long winnerId = matchResult.getWinner().getPlayerId();

        Tournament tournament = tournamentRepository.findById(tournamentId)
                .orElseThrow(() -> new RuntimeException("Tournament not found"));

        Player player1 = playerRepository.findById(player1Id)
                .orElseThrow(() -> new RuntimeException("Player 1 not found"));

        Player player2 = playerRepository.findById(player2Id)
                .orElseThrow(() -> new RuntimeException("Player 2 not found"));

        Player winner = playerRepository.findById(winnerId)
                .orElseThrow(() -> new RuntimeException("Winner not found"));

        matchResult.setTournament(tournament);
        matchResult.setPlayer1(player1);
        matchResult.setPlayer2(player2);
        matchResult.setWinner(winner);

//        return matchResultRepository.save(matchResult);
        MatchResult saved = matchResultRepository.save(matchResult);
        return matchResultRepository.findById(saved.getMatchId()).orElse(saved);
    }
    

    // Get All Match Results
    public List<MatchResult> getAllMatchResults() {
        return matchResultRepository.findAll();
    }

    // Get Match Result By ID
    public MatchResult getMatchResultById(Long id) {
        return matchResultRepository.findById(id).orElse(null);
    }

    // Delete Match Result
    public String deleteMatchResult(Long id) {
        matchResultRepository.deleteById(id);
        return "Match Result Deleted Successfully";
    }
 // Generate Random Matches
    public List<MatchResult> generateRandomMatches(Long tournamentId) {

        Tournament tournament = tournamentRepository.findById(tournamentId)
                .orElseThrow(() -> new RuntimeException("Tournament not found"));

        List<TournamentPlayer> tournamentPlayers =
                tournamentPlayerRepository.findByTournament_TournamentId(tournamentId);

        List<Player> players = new ArrayList<>();

        for (TournamentPlayer tp : tournamentPlayers) {
            players.add(tp.getPlayer());
        }

        if (players.size() < 2) {
            throw new RuntimeException("Minimum 2 players required");
        }

        Collections.shuffle(players);

        Random random = new Random();

        List<MatchResult> results = new ArrayList<>();

        for (int i = 0; i < players.size() - 1; i += 2) {

            Player player1 = players.get(i);
            Player player2 = players.get(i + 1);

            Player winner = random.nextBoolean() ? player1 : player2;

            MatchResult match = new MatchResult();

            match.setTournament(tournament);
            match.setPlayer1(player1);
            match.setPlayer2(player2);
            match.setWinner(winner);

            MatchResult saved = matchResultRepository.save(match);

            saved = matchResultRepository.findById(saved.getMatchId()).orElse(saved);

            results.add(saved);
        }

        return results;
    }
}