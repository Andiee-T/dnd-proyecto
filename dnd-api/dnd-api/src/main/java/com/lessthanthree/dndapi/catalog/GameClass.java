package com.lessthanthree.dndapi.catalog;

import jakarta.persistence.*;

@Entity
@Table(name = "class")
public class GameClass {
    @Id
    private Integer id;
    private String name;
    @Column(name = "hit_die") private Integer hitDie;
    private String caster;
    @Column(name = "subclass_level") private Integer subclassLevel;

    @ManyToOne
    @JoinColumn(name = "primary_ability_id")
    private Ability primaryAbility;

    @ManyToOne
    @JoinColumn(name = "spell_ability_id")
    private Ability spellAbility;   // puede ser null (el guerrero no lanza conjuros)

    public Integer getId() { return id; }
    public String getName() { return name; }
    public Integer getHitDie() { return hitDie; }
    public String getCaster() { return caster; }
    public Integer getSubclassLevel() { return subclassLevel; }
    public Ability getPrimaryAbility() { return primaryAbility; }
    public Ability getSpellAbility() { return spellAbility; }
}