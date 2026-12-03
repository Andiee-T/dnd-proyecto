package com.lessthanthree.dndapi.character;

import org.springframework.data.jpa.repository.JpaRepository;

public interface CharacterSummaryRepository extends JpaRepository<CharacterSummary, Integer> {
}