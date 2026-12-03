package com.lessthanthree.dndapi.catalog;

import jakarta.persistence.*;

@Entity
@Table(name = "spell")
public class Spell {
    @Id
    private Integer id;
    private String name;
    private Integer level;            // 0 = truco
    private boolean concentration;
    private boolean ritual;

    @ManyToOne
    @JoinColumn(name = "school_id")
    private MagicSchool school;

    public Integer getId() { return id; }
    public String getName() { return name; }
    public Integer getLevel() { return level; }
    public boolean isConcentration() { return concentration; }
    public boolean isRitual() { return ritual; }
    public MagicSchool getSchool() { return school; }
}