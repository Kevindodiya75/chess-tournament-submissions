package com.example.demo.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import com.example.demo.entity.MatchResult;
import com.example.demo.service.MatchResultService;

@RestController
@RequestMapping("/match-result")
public class MatchResultController {
	@PostMapping("/generate/{tournamentId}")
	public List<MatchResult> generateRandomMatches(
	        @PathVariable Long tournamentId) {

	    return matchResultService.generateRandomMatches(tournamentId);
	}
    @Autowired
    private MatchResultService matchResultService;

    // Save Match Result
    @PostMapping
    public MatchResult saveMatchResult(@RequestBody MatchResult matchResult) {
        return matchResultService.saveMatchResult(matchResult);
    }

    // Get All Match Results
    @GetMapping
    public List<MatchResult> getAllMatchResults() {
        return matchResultService.getAllMatchResults();
    }

    // Get Match Result By ID
    @GetMapping("/{id}")
    public MatchResult getMatchResultById(@PathVariable Long id) {
        return matchResultService.getMatchResultById(id);
    }

    // Delete Match Result
    @DeleteMapping("/{id}")
    public String deleteMatchResult(@PathVariable Long id) {
        return matchResultService.deleteMatchResult(id);
    }
}