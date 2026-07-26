package com.example.demo.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.example.demo.entity.Ranking;
import java.util.List;

;

@Repository
public interface RankingRepository extends JpaRepository<Ranking, Long> {
	List<Ranking> findAllByOrderByWinsDesc();

}