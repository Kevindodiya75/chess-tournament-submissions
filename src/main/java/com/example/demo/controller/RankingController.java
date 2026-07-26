package com.example.demo.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import com.example.demo.entity.Ranking;
import com.example.demo.service.RankingService;

@RestController
@RequestMapping("/ranking")
public class RankingController {

    @Autowired
    private RankingService rankingService;

    // Save Ranking
    @PostMapping
    public Ranking saveRanking(@RequestBody Ranking ranking) {
        return rankingService.saveRanking(ranking);
    }
    
    @GetMapping("/leaderboard")
    public List<Ranking> leaderboard() {
        return rankingService.getLeaderboard();
    }
    
    // Get All Rankings
    @GetMapping
    public List<Ranking> getAllRankings() {
        return rankingService.getAllRankings();
    }

    // Get Ranking By ID
    @GetMapping("/{id}")
    public Ranking getRankingById(@PathVariable Long id) {
        return rankingService.getRankingById(id);
    }

    // Update Ranking
    @PutMapping("/{id}")
    public Ranking updateRanking(@PathVariable Long id,
                                 @RequestBody Ranking ranking) {
        return rankingService.updateRanking(id, ranking);
    }

    // Delete Ranking
    @DeleteMapping("/{id}")
    public String deleteRanking(@PathVariable Long id) {
        return rankingService.deleteRanking(id);
    }
}