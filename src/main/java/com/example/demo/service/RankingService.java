package com.example.demo.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.example.demo.entity.Player;
import com.example.demo.entity.Ranking;
import com.example.demo.entity.Tournament;
import com.example.demo.repository.PlayerRepository;
import com.example.demo.repository.RankingRepository;
import com.example.demo.repository.TournamentRepository;

@Service
public class RankingService {

    @Autowired
    private RankingRepository rankingRepository;

    @Autowired
    private TournamentRepository tournamentRepository;

    @Autowired
    private PlayerRepository playerRepository;

    // Save Ranking
    public Ranking saveRanking(Ranking ranking) {

        Long tournamentId = ranking.getTournament().getTournamentId();
        Long playerId = ranking.getPlayer().getPlayerId();

        Tournament tournament = tournamentRepository.findById(tournamentId)
                .orElseThrow(() -> new RuntimeException("Tournament not found"));

        Player player = playerRepository.findById(playerId)
                .orElseThrow(() -> new RuntimeException("Player not found"));

        ranking.setTournament(tournament);
        ranking.setPlayer(player);

        return rankingRepository.save(ranking);
    }
    public List<Ranking> getLeaderboard() {
        return rankingRepository.findAllByOrderByWinsDesc();
    }

    // Get All Rankings
    public List<Ranking> getAllRankings() {
        return rankingRepository.findAll();
    }

    // Get Ranking By ID
    public Ranking getRankingById(Long id) {
        return rankingRepository.findById(id).orElse(null);
    }

    // Update Ranking
    public Ranking updateRanking(Long id, Ranking ranking) {

        Ranking existing = rankingRepository.findById(id).orElse(null);

        if (existing != null) {

            existing.setWins(ranking.getWins());
            existing.setLosses(ranking.getLosses());
            existing.setRankPosition(ranking.getRankPosition());

            return rankingRepository.save(existing);
        }

        return null;
    }

    // Delete Ranking
    public String deleteRanking(Long id) {
        rankingRepository.deleteById(id);
        return "Ranking Deleted Successfully";
    }
}