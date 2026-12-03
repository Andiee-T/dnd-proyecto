package com.lessthanthree.dndapi.catalog;

import org.springframework.data.jpa.repository.JpaRepository;

public interface SpellRepository extends JpaRepository<Spell, Integer> {
}