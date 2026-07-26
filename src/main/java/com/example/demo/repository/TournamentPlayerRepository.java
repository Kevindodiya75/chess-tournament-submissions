package com.example.demo.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.example.demo.entity.Player;
import com.example.demo.entity.Tournament;
import com.example.demo.entity.TournamentPlayer;

@Repository
public interface TournamentPlayerRepository extends JpaRepository<TournamentPlayer, Long> {

    boolean existsByTournamentAndPlayer(Tournament tournament, Player player);

    List<TournamentPlayer> findByTournament_TournamentId(Long tournamentId);
}