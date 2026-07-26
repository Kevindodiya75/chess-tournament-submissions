package com.example.demo.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.example.demo.entity.Tournament;
import com.example.demo.repository.TournamentRepository;

@Service
public class TournamentService {

    @Autowired
    private TournamentRepository tournamentRepository;

    // Save Tournament
    public Tournament saveTournament(Tournament tournament) {
        return tournamentRepository.save(tournament);
    }

    // Get All Tournaments
    public List<Tournament> getAllTournaments() {
        return tournamentRepository.findAll();
    }

    // Get Tournament By ID
    public Tournament getTournamentById(Long id) {
        return tournamentRepository.findById(id).orElse(null);
    }

    // Update Tournament
    public Tournament updateTournament(Long id, Tournament tournament) {

        Tournament existing = tournamentRepository.findById(id).orElse(null);

        if (existing != null) {

            existing.setTournamentName(tournament.getTournamentName());
            existing.setLocation(tournament.getLocation());
            existing.setStartDate(tournament.getStartDate());
            existing.setEndDate(tournament.getEndDate());
            existing.setTotalPlayers(tournament.getTotalPlayers());

            return tournamentRepository.save(existing);
        }

        return null;
    }

    // Delete Tournament
    public String deleteTournament(Long id) {
        tournamentRepository.deleteById(id);
        return "Tournament Deleted Successfully";
    }
}