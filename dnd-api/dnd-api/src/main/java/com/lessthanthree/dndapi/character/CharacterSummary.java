package com.lessthanthree.dndapi.character;

import jakarta.persistence.*;
import org.hibernate.annotations.Immutable;

@Entity
@Immutable                         // NO SE PUEDE MODIFICAR!!
@Table(name = "v_character_main")
public class CharacterSummary {
    @Id
    @Column(name = "character_id") private Integer characterId;
    @Column(name = "character_name") private String characterName;
    private Integer level;
    @Column(name = "is_alive") private boolean alive;
    private String race;
    @Column(name = "class") private String className;
    private String subclass;
    private String background;

    public Integer getCharacterId() { return characterId; }
    public String getCharacterName() { return characterName; }
    public Integer getLevel() { return level; }
    public boolean isAlive() { return alive; }
    public String getRace() { return race; }
    public String getClassName() { return className; }
    public String getSubclass() { return subclass; }
    public String getBackground() { return background; }
}